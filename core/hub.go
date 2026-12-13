package main

import (
	"cmp"
	"context"
	"encoding/json"
	"fmt"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/common/observable"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/component/mmdb"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/component/updater"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/features"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/listener"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/ntp"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mihomo/tunnel/statistic"
	"golang.org/x/exp/slices"
	"net"
	"os"
	"path/filepath"
	"runtime"
	"runtime/debug"
	"strconv"
	"sync"
	"sync/atomic"
	"time"
)

var (
	isInit              atomic.Bool
	externalProviders   = map[string]cp.Provider{}
	externalProvidersMu sync.RWMutex
	logSubscriber       observable.Subscription[log.Event]
	logMu               sync.Mutex
	logEnabled          atomic.Bool
	requestsNotify      atomic.Bool
)

func handleInitClash(paramsString string) bool {
	runLock.Lock()
	defer runLock.Unlock()
	var params = InitParams{}
	err := json.Unmarshal([]byte(paramsString), &params)
	if err != nil {
		return false
	}
	version = params.Version
	constant.SetHomeDir(params.HomeDir)
	isInit.Store(true)
	return isInit.Load()
}

func handleStartListener() bool {
	runLock.Lock()
	defer runLock.Unlock()
	isRunning.Store(true)
	updateListeners()
	resolver.ResetConnection()
	return true
}

func handleStopListener() bool {
	runLock.Lock()
	defer runLock.Unlock()
	isRunning.Store(false)
	listener.StopListener()
	resolver.ResetConnection()
	return true
}

func handleGetIsInit() bool {
	return isInit.Load()
}

func handleForceGC() {
	log.Infoln("[APP] request force GC")
	runtime.GC()
	if features.Android {
		debug.FreeOSMemory()
	}
}

func handleShutdown() bool {
	requestsNotify.Store(false)
	handleStopLog()
	stopListeners()
	executor.Shutdown()
	handleForceGC()
	isInit.Store(false)
	return true
}

func handleValidateConfig(path string) string {
	buf, err := readFile(path)
	_, err = config.UnmarshalRawConfig(buf)
	if err != nil {
		return err.Error()
	}
	return ""
}

func handleGetProxies() ProxiesData {
	runLock.Lock()
	defer runLock.Unlock()

	nameList := config.GetProxyNameList()

	proxies := tunnel.AllProxies()

	hasGlobal := false

	allNames := make([]string, 0, len(nameList)+1)

	for _, name := range nameList {
		if name == "GLOBAL" {
			hasGlobal = true
		}

		p, ok := proxies[name]
		if !ok || p == nil {
			continue
		}
		switch p.Type() {
		case constant.Selector, constant.URLTest, constant.Fallback, constant.Relay, constant.LoadBalance:
			allNames = append(allNames, name)
		default:
		}
	}

	if !hasGlobal {
		if p, ok := proxies["GLOBAL"]; ok && p != nil {
			allNames = append([]string{"GLOBAL"}, allNames...)
		}
	}

	return ProxiesData{
		All:     allNames,
		Proxies: proxies,
	}
}

func handleChangeProxy(data string, fn func(string string)) {
	runLock.Lock()
	safeGoWithCleanup("changeProxy", func() {
		fn("internal panic")
	}, func() {
		defer runLock.Unlock()
		var params = &ChangeProxyParams{}
		err := json.Unmarshal([]byte(data), params)
		if err != nil {
			fn(err.Error())
			return
		}
		if params.GroupName == nil || params.ProxyName == nil {
			fn("missing group-name or proxy-name")
			return
		}
		groupName := *params.GroupName
		proxyName := *params.ProxyName
		proxies := tunnel.AllProxies()
		group, ok := proxies[groupName]
		if !ok {
			fn("Not found group")
			return
		}
		adapterProxy, ok := group.(*adapter.Proxy)
		if !ok {
			fn("Invalid proxy group")
			return
		}
		selector, ok := adapterProxy.ProxyAdapter.(outboundgroup.SelectAble)
		if !ok {
			fn("Group is not selectable")
			return
		}
		if proxyName == "" {
			selector.ForceSet(proxyName)
		} else {
			err = selector.Set(proxyName)
		}
		if err != nil {
			fn(err.Error())
			return
		}

		fn("")
	})
}

func handleGetTraffic(onlyStatisticsProxy bool) string {
	up, down := statistic.DefaultManager.NowTraffic(onlyStatisticsProxy)
	traffic := map[string]int64{
		"up":   up,
		"down": down,
	}
	data, err := json.Marshal(traffic)
	if err != nil {
		logError("Error: %s", err)
		return ""
	}
	return string(data)
}

func handleGetTotalTraffic(onlyStatisticsProxy bool) string {
	up, down := statistic.DefaultManager.TotalTraffic(onlyStatisticsProxy)
	traffic := map[string]int64{
		"up":   up,
		"down": down,
	}
	data, err := json.Marshal(traffic)
	if err != nil {
		logError("Error: %s", err)
		return ""
	}
	return string(data)
}

func handleResetTraffic() {
	statistic.DefaultManager.ResetStatistic()
}

func handleGetNodeTraffic() string {
	raw := statistic.DefaultManager.NodeTraffic()
	out := make(map[string]map[string]int64, len(raw))
	for chain, stats := range raw {
		out[chain] = map[string]int64{
			"up":   stats.Upload,
			"down": stats.Download,
		}
	}
	data, err := json.Marshal(out)
	if err != nil {
		logError("Error: %s", err)
		return "{}"
	}
	return string(data)
}

func handleAsyncTestDelay(paramsString string, fn func(string)) {
	mBatch.Go(paramsString, func() (bool, error) {
		// handleAction recovers panics, but recover() only covers the goroutine
		// it runs in and mBatch.Go starts a new one — so a panic in here is not
		// caught by anything above and takes the process down. On Android that
		// is the :remote process, which means the tunnel dies because a delay
		// test went wrong. Recover here, report the node as unreachable, and
		// let the rest of the batch finish.
		defer func() {
			if r := recover(); r != nil {
				buf := make([]byte, 4096)
				n := runtime.Stack(buf, false)
				logError("panic in delay test: %v\n%s", r, buf[:n])
				fn("")
			}
		}()
		var params = &TestDelayParams{}
		err := json.Unmarshal([]byte(paramsString), params)
		if err != nil {
			fn("")
			return false, nil
		}

		expectedStatus, err := utils.NewUnsignedRanges[uint16]("")
		if err != nil {
			fn("")
			return false, nil
		}

		proxies := tunnel.AllProxies()
		proxy := proxies[params.ProxyName]

		delayData := &Delay{
			Name: params.ProxyName,
		}

		if proxy == nil {
			delayData.Value = -1
			delayData.Message = "proxy not found"
			data, _ := json.Marshal(delayData)
			fn(string(data))
			return false, nil
		}

		testUrl := constant.DefaultTestURL

		if params.TestUrl != "" {
			testUrl = params.TestUrl
		}
		delayData.Url = testUrl
		// Retry once on failure so a single dropped packet / transient timeout
		// doesn't mark a healthy node as dead (the common "false red" in the
		// node list and diagnostics). Each attempt gets its own timeout budget.
		var delay uint16
		for attempt := 0; attempt < 2; attempt++ {
			ctx, cancel := context.WithTimeout(context.Background(), time.Millisecond*time.Duration(params.Timeout))
			delay, err = proxy.URLTest(ctx, testUrl, expectedStatus)
			cancel()
			if err == nil && delay != 0 {
				break
			}
		}
		if err != nil || delay == 0 {
			delayData.Value = -1
			if err != nil {
				delayData.Message = err.Error()
			} else {
				delayData.Message = "no response (unexpected status or empty reply)"
			}
			data, _ := json.Marshal(delayData)
			fn(string(data))
			return false, nil
		}

		delayData.Value = int32(delay)
		data, _ := json.Marshal(delayData)
		fn(string(data))
		return false, nil
	})
}

func handleGetConnections() string {
	runLock.Lock()
	defer runLock.Unlock()
	snapshot := statistic.DefaultManager.Snapshot()
	data, err := json.Marshal(snapshot)
	if err != nil {
		logError("Error: %s", err)
		return ""
	}
	return string(data)
}

func handleCloseConnections() bool {
	runLock.Lock()
	defer runLock.Unlock()
	closeConnections()
	return true
}

func closeConnections() {
	statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
		err := c.Close()
		if err != nil {
			return false
		}
		return true
	})
}

func handleResetConnections() bool {
	runLock.Lock()
	defer runLock.Unlock()
	resolver.ResetConnection()
	return true
}

func handleCloseConnection(connectionId string) bool {
	runLock.Lock()
	defer runLock.Unlock()
	c := statistic.DefaultManager.Get(connectionId)
	if c == nil {
		return false
	}
	_ = c.Close()
	return true
}

func handleGetExternalProviders() string {
	runLock.Lock()
	providersMap := getExternalProvidersRaw()
	runLock.Unlock()

	externalProvidersMu.Lock()
	externalProviders = providersMap
	externalProvidersMu.Unlock()

	eps := make([]ExternalProvider, 0, len(providersMap))
	for _, p := range providersMap {
		externalProvider, err := toExternalProvider(p)
		if err != nil {
			continue
		}
		eps = append(eps, *externalProvider)
	}
	slices.SortFunc(eps, func(a, b ExternalProvider) int {
		return cmp.Compare(a.Name, b.Name)
	})
	data, err := json.Marshal(eps)
	if err != nil {
		return ""
	}
	return string(data)
}

func handleGetExternalProvider(externalProviderName string) string {
	externalProvidersMu.RLock()
	externalProvider, exist := externalProviders[externalProviderName]
	externalProvidersMu.RUnlock()
	if !exist {
		return ""
	}
	runLock.Lock()
	e, err := toExternalProvider(externalProvider)
	runLock.Unlock()
	if err != nil {
		return ""
	}
	data, err := json.Marshal(e)
	if err != nil {
		return ""
	}
	return string(data)
}

func handleUpdateGeoData(geoType string, geoName string, fn func(value string)) {
	safeGoWithCleanup("updateGeoData", func() {
		fn("internal panic")
	}, func() {
		path := constant.Path.Resolve(geoName)
		switch geoType {
		case "MMDB":
			err := updater.UpdateMMDBWithPath(path)
			if err != nil {
				fn(err.Error())
				return
			}
		case "ASN":
			err := updater.UpdateASNWithPath(path)
			if err != nil {
				fn(err.Error())
				return
			}
		case "GEOIP":
			err := updater.UpdateGeoIpWithPath(path)
			if err != nil {
				fn(err.Error())
				return
			}
		case "GEOSITE":
			err := updater.UpdateGeoSiteWithPath(path)
			if err != nil {
				fn(err.Error())
				return
			}
		}
		fn("")
	})
}

func handleUpdateExternalProvider(providerName string, fn func(value string)) {
	safeGoWithCleanup("updateExternalProvider", func() {
		fn("internal panic")
	}, func() {
		externalProvidersMu.RLock()
		externalProvider, exist := externalProviders[providerName]
		externalProvidersMu.RUnlock()
		if !exist {
			fn("external provider is not exist")
			return
		}
		err := externalProvider.Update()
		if err != nil {
			fn(err.Error())
			return
		}
		fn("")
	})
}

func handleSideLoadExternalProvider(providerName string, data []byte, fn func(value string)) {
	safeGoWithCleanup("sideLoadExternalProvider", func() {
		fn("internal panic")
	}, func() {
		externalProvidersMu.RLock()
		externalProvider, exist := externalProviders[providerName]
		externalProvidersMu.RUnlock()
		if !exist {
			fn("external provider is not exist")
			return
		}
		runLock.Lock()
		err := sideUpdateExternalProvider(externalProvider, data)
		runLock.Unlock()
		if err != nil {
			fn(err.Error())
			return
		}
		fn("")
	})
}

func handleSuspend(suspended bool) bool {
	if suspended {
		resolver.StoreFakePoolState()
		tunnel.OnSuspend()
	} else {
		tunnel.OnRunning()
	}
	return true
}

func handleStartLog() {
	logMu.Lock()
	if logSubscriber != nil {
		log.UnSubscribe(logSubscriber)
		logSubscriber = nil
	}
	sub := log.Subscribe()
	logSubscriber = sub
	logEnabled.Store(true)
	logMu.Unlock()

	safeGo("logSubscriber", func() {
		for logData := range sub {
			if logData.LogLevel < log.Level() {
				continue
			}
			message := &Message{
				Type: LogMessage,
				Data: logData,
			}
			sendMessage(*message)
		}
	})
}

func handleStopLog() {
	logMu.Lock()
	defer logMu.Unlock()
	logEnabled.Store(false)
	if logSubscriber != nil {
		log.UnSubscribe(logSubscriber)
		logSubscriber = nil
	}
}

func handleGetCountryCode(ip string, fn func(value string)) {
	safeGoWithCleanup("getCountryCode", func() {
		fn("")
	}, func() {
		runLock.Lock()
		defer runLock.Unlock()
		codes := mmdb.IPInstance().LookupCode(net.ParseIP(ip))
		if len(codes) == 0 {
			fn("")
			return
		}
		fn(codes[0])
	})
}

func handleGetMemory(fn func(value string)) {
	safeGoWithCleanup("getMemory", func() {
		fn("")
	}, func() {
		fn(strconv.FormatUint(statistic.DefaultManager.Memory(), 10))
	})
}

func handleGetConfig(path string) (*config.RawConfig, error) {
	bytes, err := readFile(path)
	if err != nil {
		return nil, err
	}
	prof, err := config.UnmarshalRawConfig(bytes)
	if err != nil {
		return nil, err
	}
	return prof, nil
}

func handleCrash() {
	panic("handle invoke crash")
}

func handleUpdateConfig(bytes []byte) string {
	var params = &UpdateParams{}
	err := json.Unmarshal(bytes, params)
	if err != nil {
		return err.Error()
	}
	updateConfig(params)
	return ""
}

func handleDelFile(path string, result ActionResult) {
	safeGoWithCleanup("deleteFile", func() {
		result.error("internal panic")
	}, func() {
		homeDir := filepath.Clean(constant.Path.HomeDir())
		cleaned := filepath.Clean(constant.Path.Resolve(path))
		// Strictly confine deletion inside the core's configured home directory
		// and refuse deleting the home directory root itself.
		if homeDir == "" || homeDir == "." || cleaned == homeDir || !isStrictSubpath(homeDir, cleaned) {
			result.success("forbidden path")
			return
		}
		fileInfo, err := os.Stat(cleaned)
		if err != nil {
			if !os.IsNotExist(err) {
				result.success(err.Error())
				return
			}
			result.success("")
			return
		}
		if fileInfo.IsDir() {
			err = os.RemoveAll(cleaned)
			if err != nil {
				result.success(err.Error())
				return
			}
		} else {
			err = os.Remove(cleaned)
			if err != nil {
				result.success(err.Error())
				return
			}
		}
		result.success("")
	})
}

func isStrictSubpath(baseDir string, target string) bool {
	rel, err := filepath.Rel(baseDir, target)
	if err != nil || rel == "." || rel == ".." {
		return false
	}
	return filepath.IsLocal(rel)
}

func handleSetupConfig(bytes []byte) string {
	if !isInit.Load() {
		return "not initialized"
	}
	var params = defaultSetupParams()
	err := UnmarshalJson(bytes, params)
	if err != nil {
		logError("unmarshalRawConfig error %v", err)
		// Fall back to defaults, but say so if even that fails rather than
		// swallowing it — applyConfig now reports an unusable config instead of
		// crashing, and that reason is worth surfacing to the caller.
		if fallbackErr := applyConfig(defaultSetupParams()); fallbackErr != nil {
			logError("fallback applyConfig failed: %v", fallbackErr)
			return fmt.Sprintf("%v (fallback failed: %v)", err, fallbackErr)
		}
		return err.Error()
	}
	err = applyConfig(params)
	if err != nil {
		return err.Error()
	}
	return ""
}

func init() {
	adapter.UrlTestHook = func(url string, name string, delay uint16) {
		delayData := &Delay{
			Url:  url,
			Name: name,
		}
		if delay == 0 {
			delayData.Value = -1
		} else {
			delayData.Value = int32(delay)
		}
		sendMessage(Message{
			Type: DelayMessage,
			Data: delayData,
		})
	}
	statistic.DefaultRequestNotify = func(c statistic.Tracker) {
		if !requestsNotify.Load() && !logEnabled.Load() {
			return
		}
		sendMessage(Message{
			Type: RequestMessage,
			Data: c,
		})
	}
	executor.DefaultProviderLoadedHook = func(providerName string) {
		sendMessage(Message{
			Type: LoadedMessage,
			Data: providerName,
		})
	}
	ntp.SetSkewCallback(func(offset time.Duration) {
		sendMessage(Message{
			Type: ClockSkewMessage,
			Data: int64(offset.Seconds()),
		})
	})
}
