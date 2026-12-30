package main

import (
	b "bytes"
	"encoding/json"
	"errors"
	"fmt"
	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/inbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/component/updater"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/features"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/hub"
	"github.com/metacubex/mihomo/hub/executor"
	"github.com/metacubex/mihomo/hub/route"
	"github.com/metacubex/mihomo/listener"
	"github.com/metacubex/mihomo/log"
	rp "github.com/metacubex/mihomo/rules/provider"
	"github.com/metacubex/mihomo/tunnel"
	"golang.org/x/sync/semaphore"
	"net"
	"net/netip"
	"os"
	"path/filepath"
	"runtime"
	"slices"
	"sync"
	"sync/atomic"
)

var (
	currentConfig *config.Config
	version       atomic.Int32
	isRunning     atomic.Bool
	runLock       sync.Mutex
	geoMu         sync.Mutex
	delaySem      = semaphore.NewWeighted(50)
	debugError    = false
)

func getExternalProvidersRaw() map[string]cp.Provider {
	eps := make(map[string]cp.Provider)
	for n, p := range tunnel.Providers() {
		if p.VehicleType() != cp.Compatible {
			eps[n] = p
		}
	}
	for n, p := range tunnel.RuleProviders() {
		if p.VehicleType() != cp.Compatible {
			eps[n] = p
		}
	}
	return eps
}

func toExternalProvider(p cp.Provider) (*ExternalProvider, error) {
	switch p.(type) {
	case *provider.ProxySetProvider:
		psp := p.(*provider.ProxySetProvider)
		return &ExternalProvider{
			Name:             psp.Name(),
			Type:             psp.Type().String(),
			VehicleType:      psp.VehicleType().String(),
			Count:            psp.Count(),
			UpdateAt:         psp.UpdatedAt(),
			Path:             psp.Vehicle().Path(),
			SubscriptionInfo: psp.GetSubscriptionInfo(),
		}, nil
	case *rp.RuleSetProvider:
		rsp := p.(*rp.RuleSetProvider)
		return &ExternalProvider{
			Name:        rsp.Name(),
			Type:        rsp.Type().String(),
			VehicleType: rsp.VehicleType().String(),
			Count:       rsp.Count(),
			UpdateAt:    rsp.UpdatedAt(),
			Path:        rsp.Vehicle().Path(),
		}, nil
	default:
		return nil, errors.New("not external provider")
	}
}

func sideUpdateExternalProvider(p cp.Provider, bytes []byte) error {
	switch p.(type) {
	case *provider.ProxySetProvider:
		psp := p.(*provider.ProxySetProvider)
		_, _, err := psp.SideUpdate(bytes)
		if err != nil {
			return err
		}
		return nil
	case *rp.RuleSetProvider:
		rsp := p.(*rp.RuleSetProvider)
		_, _, err := rsp.SideUpdate(bytes)
		if err != nil {
			return err
		}
		return nil
	default:
		return errors.New("not external provider")
	}
}

func hasHostGlobalIPv6() bool {
	ifaces, err := net.Interfaces()
	if err != nil {
		return false
	}
	for _, iface := range ifaces {
		if iface.Flags&net.FlagUp == 0 || iface.Flags&net.FlagLoopback != 0 {
			continue
		}
		addrs, err := iface.Addrs()
		if err != nil {
			continue
		}
		for _, addr := range addrs {
			ipNet, ok := addr.(*net.IPNet)
			if !ok || ipNet.IP == nil {
				continue
			}
			ip := ipNet.IP
			if ip.To4() != nil {
				continue
			}
			if ip.IsGlobalUnicast() && !ip.IsPrivate() {
				return true
			}
		}
	}
	return false
}

func updateListeners(general *config.General) error {
	if !isRunning.Load() {
		return nil
	}
	listeners := currentConfig.Listeners
	listener.PatchInboundListeners(listeners, activeTunnel, true)

	allowLan := general.AllowLan
	listener.SetAllowLan(allowLan)
	inbound.SetSkipAuthPrefixes(general.SkipAuthPrefixes)
	inbound.SetAllowedIPs(general.LanAllowedIPs)
	inbound.SetDisAllowedIPs(general.LanDisAllowedIPs)

	bindAddress := general.BindAddress
	listener.SetBindAddress(bindAddress)
	listener.ReCreateHTTP(general.Port, activeTunnel)
	listener.ReCreateSocks(general.SocksPort, activeTunnel)
	listener.ReCreateRedir(general.RedirPort, activeTunnel)
	listener.ReCreateTProxy(general.TProxyPort, activeTunnel)
	if err := listener.ReCreateMixed(general.MixedPort, activeTunnel); err != nil {
		return fmt.Errorf("mixed-port %d: %w", general.MixedPort, err)
	}
	listener.ReCreateShadowSocks(general.ShadowSocksConfig, activeTunnel)
	listener.ReCreateVmess(general.VmessConfig, activeTunnel)
	listener.ReCreateTuic(general.TuicServer, activeTunnel)
	if !features.Android {
		tunCfg := general.Tun
		if tunCfg.Enable && !general.IPv6 && len(tunCfg.Inet6Address) == 0 && hasHostGlobalIPv6() {
			tunCfg.Inet6Address = []netip.Prefix{netip.MustParsePrefix("fdfe:dcba:9876::1/126")}
		}
		if err := listener.ReCreateTun(tunCfg, activeTunnel); err != nil {
			return fmt.Errorf("TUN: %w", err)
		}
	}
	requireTun := runtime.GOOS == "windows" && general.Tun.Enable
	return checkStartedListeners(general.MixedPort, listener.GetPorts(), requireTun, requireTun && listener.GetTunConf().Enable)
}

func stopListeners() {
	listener.StopListener()
}

func patchSelectGroup(mapping map[string]string) {
	for name, proxy := range tunnel.AllProxies() {
		outbound, ok := proxy.(*adapter.Proxy)
		if !ok {
			continue
		}

		selector, ok := outbound.ProxyAdapter.(outboundgroup.SelectAble)
		if !ok {
			continue
		}

		selected, exist := mapping[name]
		if !exist {
			continue
		}

		selector.ForceSet(selected)
	}
}

func defaultSetupParams() *SetupParams {
	return &SetupParams{
		TestURL:     "https://www.gstatic.com/generate_204",
		SelectedMap: map[string]string{},
		BlockQuic:   true,
	}
}

func readFile(path string) ([]byte, error) {
	if _, err := os.Stat(path); os.IsNotExist(err) {
		return nil, err
	}
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}

	return data, err
}

// Stage listener fields before committing the rest of the runtime settings.
func stageListeners(general *config.General, params *UpdateParams) bool {
	listenersChanged := false
	if params.IPv6 != nil {
		listenersChanged = general.IPv6 != *params.IPv6 && !features.Android && general.Tun.Enable
		general.IPv6 = *params.IPv6
	}
	if params.AllowLan != nil {
		if general.AllowLan != *params.AllowLan {
			listenersChanged = true
		}
		general.AllowLan = *params.AllowLan
	}
	if params.MixedPort != nil {
		if general.MixedPort != *params.MixedPort {
			listenersChanged = true
		}
		general.MixedPort = *params.MixedPort
	}
	if params.Tun != nil {
		if general.Tun.Enable != params.Tun.Enable {
			listenersChanged = true
		}
		general.Tun.Enable = params.Tun.Enable
		// Every field below is a pointer, and the caller only sends the ones it
		// wants changed. Dereferencing unconditionally panicked the core (and
		// took the VPN down with it) on any partial tun update.
		if params.Tun.AutoRoute != nil {
			if general.Tun.AutoRoute != *params.Tun.AutoRoute {
				listenersChanged = true
			}
			general.Tun.AutoRoute = *params.Tun.AutoRoute
		}
		if params.Tun.AutoDetectInterface != nil {
			if general.Tun.AutoDetectInterface != *params.Tun.AutoDetectInterface {
				listenersChanged = true
			}
			general.Tun.AutoDetectInterface = *params.Tun.AutoDetectInterface
		}
		if params.Tun.StrictRoute != nil {
			if general.Tun.StrictRoute != *params.Tun.StrictRoute {
				listenersChanged = true
			}
			general.Tun.StrictRoute = *params.Tun.StrictRoute
		}
		if params.Tun.Device != nil {
			if general.Tun.Device != *params.Tun.Device {
				listenersChanged = true
			}
			general.Tun.Device = *params.Tun.Device
		}
		if params.Tun.RouteAddress != nil {
			if !slices.Equal(general.Tun.RouteAddress, *params.Tun.RouteAddress) {
				listenersChanged = true
			}
			general.Tun.RouteAddress = *params.Tun.RouteAddress
		}
		if params.Tun.RouteExcludeAddress != nil {
			if !slices.Equal(general.Tun.RouteExcludeAddress, *params.Tun.RouteExcludeAddress) {
				listenersChanged = true
			}
			general.Tun.RouteExcludeAddress = *params.Tun.RouteExcludeAddress
		}
		if params.Tun.DNSHijack != nil {
			if !slices.Equal(general.Tun.DNSHijack, *params.Tun.DNSHijack) {
				listenersChanged = true
			}
			general.Tun.DNSHijack = *params.Tun.DNSHijack
		}
		if params.Tun.Stack != nil {
			if general.Tun.Stack != *params.Tun.Stack {
				listenersChanged = true
			}
			general.Tun.Stack = *params.Tun.Stack
		}
	}

	return listenersChanged
}

func updateConfig(params *UpdateParams) error {
	runLock.Lock()
	defer runLock.Unlock()
	if currentConfig == nil || currentConfig.General == nil {
		return errors.New("no profile loaded")
	}
	general := currentConfig.General
	next := *general
	if stageListeners(&next, params) {
		if err := updateListeners(&next); err != nil {
			if rollbackErr := updateListeners(general); rollbackErr != nil {
				stopListenerLocked()
				return fmt.Errorf("listeners stopped: %w (restore failed: %v)", err, rollbackErr)
			}
			return fmt.Errorf("listener update rejected: %w", err)
		}
	}
	*general = next
	geoUpdaterChanged := false
	if params.Sniffing != nil {
		general.Sniffing = *params.Sniffing
		tunnel.SetSniffing(general.Sniffing)
	}
	if params.BlockQuic != nil {
		setBlockQuic(*params.BlockQuic)
	}
	if params.FindProcessMode != nil {
		general.FindProcessMode = *params.FindProcessMode
		tunnel.SetFindProcessMode(general.FindProcessMode)
	}
	if params.TCPConcurrent != nil {
		general.TCPConcurrent = *params.TCPConcurrent
		dialer.SetTcpConcurrent(general.TCPConcurrent)
	}
	if params.Interface != nil {
		general.Interface = *params.Interface
		dialer.DefaultInterface.Store(general.Interface)
	}
	if params.UnifiedDelay != nil {
		general.UnifiedDelay = *params.UnifiedDelay
		adapter.UnifiedDelay.Store(general.UnifiedDelay)
	}
	if params.Mode != nil {
		general.Mode = *params.Mode
		tunnel.SetMode(general.Mode)
	}
	if params.LogLevel != nil {
		general.LogLevel = *params.LogLevel
		log.SetLevel(general.LogLevel)
	}
	if params.IPv6 != nil {
		resolver.DisableIPv6 = !general.IPv6
		setIPv6Enabled(general.IPv6)
	}
	if params.ExternalController != nil {
		currentConfig.Controller.ExternalController = *params.ExternalController
		if currentConfig.Controller.ExternalUI != "" {
			route.SetUIPath(currentConfig.Controller.ExternalUI)
		}
		route.ReCreateServer(&route.Config{
			Addr:           currentConfig.Controller.ExternalController,
			TLSAddr:        currentConfig.Controller.ExternalControllerTLS,
			UnixAddr:       currentConfig.Controller.ExternalControllerUnix,
			PipeAddr:       currentConfig.Controller.ExternalControllerPipe,
			RoutingMark:    currentConfig.Controller.ExternalControllerRoutingMark,
			Secret:         currentConfig.Controller.Secret,
			Certificate:    currentConfig.TLS.Certificate,
			PrivateKey:     currentConfig.TLS.PrivateKey,
			ClientAuthType: currentConfig.TLS.ClientAuthType,
			ClientAuthCert: currentConfig.TLS.ClientAuthCert,
			EchKey:         currentConfig.TLS.EchKey,
			DohServer:      currentConfig.Controller.ExternalDohServer,
			IsDebug:        general.LogLevel == log.DEBUG,
			Cors: route.Cors{
				AllowOrigins:        currentConfig.Controller.Cors.AllowOrigins,
				AllowPrivateNetwork: currentConfig.Controller.Cors.AllowPrivateNetwork,
			},
		})
	}

	if params.GeoAutoUpdate != nil {
		updater.SetGeoAutoUpdate(*params.GeoAutoUpdate)
		geoUpdaterChanged = true
	}
	if params.GeoUpdateInterval != nil {
		updater.SetGeoUpdateInterval(*params.GeoUpdateInterval)
		geoUpdaterChanged = true
	}

	if geoUpdaterChanged {
		registerGeoUpdater()
	}
	return nil
}

// Starts (or restarts) the periodic GEO database refresh.
//
// Setting geo-auto-update in the config only stores the flag: mihomo starts the
// updater goroutine from its standalone main(), which we never run, so nothing
// was ever scheduled and the databases only changed when the user asked. The
// WithCancel variant cancels a previous goroutine first, so calling it on every
// config apply cannot pile up tickers.
func registerGeoUpdater() {
	if updater.GeoAutoUpdate() {
		updater.RegisterGeoUpdaterWithCancel()
	} else {
		updater.CancelGeoUpdater()
	}
}

func applyConfig(params *SetupParams) error {
	runLock.Lock()
	defer runLock.Unlock()
	constant.DefaultTestURL = params.TestURL

	// Parse into a local first. This used to assign straight into the global,
	// which meant a failed parse replaced a perfectly good running config with
	// nil — and then handed that nil to hub.ApplyConfig, whose very first act is
	// to read cfg.Controller.ExternalUI. That is the
	//
	//   internal panic: runtime error: invalid memory address or nil pointer
	//   dereference
	//
	// users hit on connect: the fallback's error was discarded with `_`, so when
	// both the profile and the built-in default failed to parse the code walked
	// into a nil dereference instead of reporting why. A panic here kills the
	// whole core process, which on Android is the separate :remote process, so
	// the app is left showing "Connecting..." against a core that no longer
	// exists.
	path := filepath.Join(constant.Path.HomeDir(), "config.yaml")
	var cfg *config.Config
	var err error
	if playStorePolicy.Load() {
		// Validate and parse one snapshot, including for a background start.
		// Never fall back to an unprotected default on a Play profile error.
		buf, readErr := os.ReadFile(path)
		if readErr != nil {
			return readErr
		}
		raw, parseErr := config.UnmarshalRawConfig(buf)
		if parseErr != nil {
			return parseErr
		}
		if policyErr := checkPlayProfile(raw); policyErr != nil {
			return policyErr
		}
		cfg, err = config.ParseRawConfig(raw)
		if err != nil {
			return err
		}
	} else {
		cfg, err = executor.ParseWithPath(path)
	}
	if err != nil {
		if currentConfig != nil {
			// Preserve the live working config instead of wiping it with DefaultRawConfig().
			return err
		}
		var fallbackErr error
		cfg, fallbackErr = config.ParseRawConfig(config.DefaultRawConfig())
		if fallbackErr != nil {
			return fmt.Errorf(
				"config unusable: %w (built-in default also failed: %v)", err, fallbackErr)
		}
	}
	if cfg == nil {
		// Belt and braces: a nil config with a nil error would still crash, and
		// the cost of checking is nothing next to taking the core down.
		return fmt.Errorf("config parsed to nil (original error: %v)", err)
	}

	currentConfig = cfg
	setBlockQuic(params.BlockQuic)
	setIPv6Enabled(cfg.General.IPv6)
	hub.ApplyConfig(currentConfig)
	patchSelectGroup(params.SelectedMap)
	if bindErr := updateListeners(currentConfig.General); bindErr != nil {
		// The profile already replaced the proxy graph. Never run the new
		// graph on leftover sockets from the previous profile.
		stopListenerLocked()
		return fmt.Errorf("listeners stopped: %w", bindErr)
	}
	registerGeoUpdater()
	// Reclaim the replaced config's memory off the hot path. This used to be a
	// synchronous runtime.GC() before the lock, stalling every connect / proxy
	// switch / settings change with a stop-the-world GC. Running it in a
	// goroutine after the new config is live keeps the memory hygiene without
	// blocking config application.
	go runtime.GC()
	return err
}

func UnmarshalJson(data []byte, v any) error {
	decoder := json.NewDecoder(b.NewReader(data))
	decoder.UseNumber()
	err := decoder.Decode(v)
	return err
}

// Runs fn in a goroutine that cannot take the process down with it.
//
// A panic in any goroutine ends the whole program in Go — there is no
// per-goroutine boundary. On Android that program is the separate :remote
// process the app talks to, so a single bad lookup in a background task made
// the core vanish with nothing to explain it, and the app just saw a dead core.
// handleAction already recovers on its own goroutine; everything spawned beyond
// it was unprotected. The callback a panicking task owed its caller still goes
// unanswered, but the caller times out against a core that is alive instead of
// one that is gone.
func safeGo(name string, fn func()) {
	safeGoWithCleanup(name, nil, fn)
}

func safeGoWithCleanup(name string, onPanic func(), fn func()) {
	go func() {
		defer func() {
			if r := recover(); r != nil {
				buf := make([]byte, 4096)
				n := runtime.Stack(buf, false)
				logError("panic in %s: %v\n%s", name, r, buf[:n])
				if onPanic != nil {
					onPanic()
				}
			}
		}()
		fn()
	}()
}

func logError(format string, args ...interface{}) {
	log.Errorln(format, args...)
	if debugError {
		fmt.Fprintf(os.Stderr, "[ERROR] "+format+"\n", args...)
	}
}
