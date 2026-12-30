//go:build cgo

package main

/*
#include <stdlib.h>
*/
import "C"

import (
	"core/platform"
	t "core/tun"
	"encoding/json"
	"errors"
	"fmt"
	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/component/process"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/dns"
	"github.com/metacubex/mihomo/listener/sing_tun"
	"github.com/metacubex/mihomo/log"
	"net"
	"strings"
	"sync"
	"sync/atomic"
	"syscall"
	"unsafe"
)

var (
	eventListener    unsafe.Pointer
	eventListenerMu  sync.RWMutex
	activeTun        atomic.Pointer[TunHandler]
	hooksInitOnce    sync.Once
	errProtectFailed = errors.New("vpn protect failed")
)

type TunHandler struct {
	listener *sing_tun.Listener
	callback unsafe.Pointer
	closed   atomic.Bool
	mu       sync.RWMutex
}

func ensureHooksInstalled() {
	hooksInitOnce.Do(func() {
		dialer.DefaultSocketHook = func(network, address string, conn syscall.RawConn) error {
			if platform.ShouldBlockConnection() {
				return errBlocked
			}
			th := activeTun.Load()
			if th == nil {
				return nil
			}
			var protectErr error
			ctrlErr := conn.Control(func(fd uintptr) {
				if !th.handleProtect(int(fd)) {
					protectErr = errProtectFailed
				}
			})
			if ctrlErr != nil {
				return ctrlErr
			}
			return protectErr
		}
		process.DefaultPackageNameResolver = func(metadata *constant.Metadata) (string, error) {
			th := activeTun.Load()
			if th == nil {
				return "", nil
			}
			src, dst := metadata.RawSrcAddr, metadata.RawDstAddr
			if src == nil || dst == nil {
				return "", process.ErrInvalidNetwork
			}
			return th.handleResolveProcess(src, dst), nil
		}
	})
}

func (th *TunHandler) start(fd int, stack, address, dns string) bool {
	runLock.Lock()
	defer runLock.Unlock()
	ensureHooksInstalled()
	activeTun.Store(th)
	tunListener := t.Start(fd, stack, address, dns, activeTunnel)
	if tunListener != nil {
		log.Infoln("TUN address: %v", tunListener.Address())
		th.mu.Lock()
		th.listener = tunListener
		th.mu.Unlock()
		return true
	}
	activeTun.CompareAndSwap(th, nil)
	th.close()
	return false
}

func (th *TunHandler) close() {
	th.closed.Store(true)
	activeTun.CompareAndSwap(th, nil)

	// Close the listener BEFORE acquiring th.mu.Lock() so any in-flight
	// dialer blocked on network I/O unblocks immediately instead of deadlocking.
	th.mu.RLock()
	listener := th.listener
	th.mu.RUnlock()
	if listener != nil {
		_ = listener.Close()
	}

	th.mu.Lock()
	cb := th.callback
	th.callback = nil
	th.listener = nil
	th.mu.Unlock()
	if cb != nil {
		releaseObject(cb)
	}
}

func (th *TunHandler) handleProtect(fd int) bool {
	th.mu.RLock()
	defer th.mu.RUnlock()
	if th.closed.Load() || th.callback == nil {
		return false
	}
	return protect(th.callback, fd)
}

func (th *TunHandler) handleResolveProcess(source, target net.Addr) string {
	th.mu.RLock()
	defer th.mu.RUnlock()
	if th.closed.Load() || th.listener == nil || th.callback == nil {
		return ""
	}
	var protocol int
	uid := -1
	switch source.Network() {
	case "udp", "udp4", "udp6":
		protocol = syscall.IPPROTO_UDP
	case "tcp", "tcp4", "tcp6":
		protocol = syscall.IPPROTO_TCP
	}
	if version.Load() < 29 {
		uid = platform.QuerySocketUidFromProcFs(source, target)
	}
	return resolveProcess(th.callback, protocol, source.String(), target.String(), uid)
}

var (
	tunLock    sync.Mutex
	errBlocked = errors.New("blocked")
	tunHandler *TunHandler
)

func handleStopTun() {
	tunLock.Lock()
	defer tunLock.Unlock()
	if tunHandler != nil {
		resolver.StoreFakePoolState()
		tunHandler.close()
		tunHandler = nil
	}
}

func handleStartTun(callback unsafe.Pointer, fd int, stack, address, dns string) bool {
	handleStopTun()
	tunLock.Lock()
	defer tunLock.Unlock()
	if fd > 0 {
		tunHandler = &TunHandler{
			callback: callback,
		}
		if !tunHandler.start(fd, stack, address, dns) {
			tunHandler = nil
			return false
		}
		return true
	} else if callback != nil {
		releaseObject(callback)
	}
	return false
}

func handleUpdateDns(value string) {
	safeGo("updateDns", func() {
		log.Infoln("[DNS] updateDns %s", value)
		raw := strings.Split(value, ",")
		servers := make([]string, 0, len(raw))
		for _, item := range raw {
			trimmed := strings.TrimSpace(item)
			if trimmed != "" {
				servers = append(servers, trimmed)
			}
		}
		dns.UpdateSystemDNS(servers)
		dns.FlushCacheWithDefaultResolver()
		resolver.ResetConnection()
	})
}

func (result ActionResult) send() {
	if result.Method != messageMethod && result.callback != nil {
		defer releaseObject(result.callback)
	}
	data, err := result.Json()
	if err != nil {
		logError("ActionResult marshal error: method=%s id=%s err=%v", result.Method, result.Id, err)
		fallback := fmt.Sprintf(`{"id":%q,"method":%q,"code":-1,"data":"marshal error"}`, result.Id, result.Method)
		if result.callback != nil {
			invokeResult(result.callback, fallback)
		}
		return
	}
	if result.callback != nil {
		invokeResult(result.callback, string(data))
	}
}

func nextHandle(action *Action, result ActionResult) bool {
	switch action.Method {
	case updateDnsMethod:
		data := action.Data.(string)
		handleUpdateDns(data)
		result.success(true)
		return true
	}
	return false
}

//export invokeAction
func invokeAction(callback unsafe.Pointer, paramsChar *C.char) {
	defer func() {
		if r := recover(); r != nil {
			logError("panic in invokeAction: %v", r)
			if callback != nil {
				invokeResult(callback, fmt.Sprintf(`{"code":-1,"data":"internal panic: %v"}`, r))
				releaseObject(callback)
			}
		}
	}()
	params := takeCString(paramsChar)
	var action = &Action{}
	err := json.Unmarshal([]byte(params), action)
	if err != nil {
		if callback != nil {
			invokeResult(callback, err.Error())
			releaseObject(callback)
		}
		return
	}
	result := ActionResult{
		Id:       action.Id,
		Method:   action.Method,
		callback: callback,
	}
	go handleAction(action, result)
}

//export startTUN
func startTUN(callback unsafe.Pointer, fd C.int, stackChar, addressChar, dnsChar *C.char) (started bool) {
	defer func() {
		if r := recover(); r != nil {
			logError("panic in startTUN: %v", r)
			started = false
		}
	}()
	ok := handleStartTun(callback, int(fd), takeCString(stackChar), takeCString(addressChar), takeCString(dnsChar))
	if !ok {
		return false
	}
	if !isRunning.Load() {
		if !handleStartListener() {
			handleStopTun()
			return false
		}
	} else {
		handleResetConnections()
	}
	return true
}

//export quickSetup
func quickSetup(callback unsafe.Pointer, initParamsChar *C.char, setupParamsChar *C.char) {
	safeGo("quickSetup", func() {
		if callback != nil {
			defer releaseObject(callback)
		}
		initParamsString := takeCString(initParamsChar)
		setupParamsString := takeCString(setupParamsChar)
		if !handleInitClash(initParamsString) {
			if callback != nil {
				invokeResult(callback, "init failed")
			}
			return
		}
		isRunning.Store(true)
		message := handleSetupConfig([]byte(setupParamsString))
		if callback != nil {
			invokeResult(callback, message)
		}
	})
}

//export setEventListener
func setEventListener(listener unsafe.Pointer) {
	defer func() {
		if r := recover(); r != nil {
			logError("panic in setEventListener: %v", r)
		}
	}()
	eventListenerMu.Lock()
	prev := eventListener
	eventListener = listener
	eventListenerMu.Unlock()
	if prev != nil {
		releaseObject(prev)
	}
}

//export getTotalTraffic
func getTotalTraffic(onlyStatisticsProxy bool) (res *C.char) {
	defer func() {
		if r := recover(); r != nil {
			logError("panic in getTotalTraffic: %v", r)
			res = C.CString("{}")
		}
	}()
	// Ownership transfers to the caller, which frees it via scoped_string.
	return C.CString(handleGetTotalTraffic(onlyStatisticsProxy))
}

//export getTraffic
func getTraffic(onlyStatisticsProxy bool) (res *C.char) {
	defer func() {
		if r := recover(); r != nil {
			logError("panic in getTraffic: %v", r)
			res = C.CString("{}")
		}
	}()
	// See getTotalTraffic: the caller owns and frees this string.
	return C.CString(handleGetTraffic(onlyStatisticsProxy))
}

func sendMessage(message Message) {
	eventListenerMu.RLock()
	defer eventListenerMu.RUnlock()
	if eventListener == nil {
		return
	}
	result := ActionResult{
		Method:   messageMethod,
		callback: eventListener,
		Data:     message,
	}
	result.send()
}

//export stopTun
func stopTun() {
	defer func() {
		if r := recover(); r != nil {
			logError("panic in stopTun: %v", r)
		}
	}()
	handleStopTun()
	if isRunning.Load() {
		handleStopListener()
	}
}

//export suspend
func suspend(suspended bool) {
	defer func() {
		if r := recover(); r != nil {
			logError("panic in suspend: %v", r)
		}
	}()
	handleSuspend(suspended)
}

//export forceGC
func forceGC() {
	defer func() {
		if r := recover(); r != nil {
			logError("panic in forceGC: %v", r)
		}
	}()
	handleForceGC()
}

//export updateDns
func updateDns(s *C.char) {
	defer func() {
		if r := recover(); r != nil {
			logError("panic in updateDns: %v", r)
		}
	}()
	handleUpdateDns(takeCString(s))
}
