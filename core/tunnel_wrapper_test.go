package main

import (
	"encoding/json"
	"net"
	"net/netip"
	"os"
	"path/filepath"
	"testing"

	"github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

type fakeTunnel struct {
	udpForwarded int
}

func (f *fakeTunnel) HandleTCPConn(net.Conn, *constant.Metadata) {}

func (f *fakeTunnel) HandleUDPPacket(packet constant.UDPPacket, _ *constant.Metadata) {
	f.udpForwarded++
}

func (f *fakeTunnel) NatTable() constant.NatTable { return nil }

type fakeUDPPacket struct {
	dropped bool
}

func (p *fakeUDPPacket) Data() []byte                                 { return nil }
func (p *fakeUDPPacket) WriteBack([]byte, net.Addr) (int, error)      { return 0, nil }
func (p *fakeUDPPacket) Drop()                                        { p.dropped = true }
func (p *fakeUDPPacket) LocalAddr() net.Addr                          { return nil }

func TestQuicFilterTunnelGlobalMode(t *testing.T) {
	tests := []struct {
		name      string
		enabled   bool
		mode      tunnel.TunnelMode
		dstIP     string
		dstPort   uint16
		wantDrop  bool
	}{
		{name: "blocks public UDP/443 in Global mode", enabled: true, mode: tunnel.Global, dstIP: "198.18.0.1", dstPort: 443, wantDrop: true},
		{name: "blocks domain-only UDP/443 in Global mode", enabled: true, mode: tunnel.Global, dstIP: "", dstPort: 443, wantDrop: true},
		{name: "allows private IP UDP/443", enabled: true, mode: tunnel.Global, dstIP: "192.168.1.1", dstPort: 443, wantDrop: false},
		{name: "allows loopback UDP/443", enabled: true, mode: tunnel.Global, dstIP: "127.0.0.1", dstPort: 443, wantDrop: false},
		{name: "allows non-443 UDP", enabled: true, mode: tunnel.Global, dstIP: "1.1.1.1", dstPort: 53, wantDrop: false},
		{name: "allows UDP/443 when disabled", enabled: false, mode: tunnel.Global, dstIP: "1.1.1.1", dstPort: 443, wantDrop: false},
		{name: "defers to rules in Rule mode", enabled: true, mode: tunnel.Rule, dstIP: "1.1.1.1", dstPort: 443, wantDrop: false},
		{name: "allows UDP/443 in Direct mode", enabled: true, mode: tunnel.Direct, dstIP: "1.1.1.1", dstPort: 443, wantDrop: false},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			inner := &fakeTunnel{}
			wrapper := &quicFilterTunnel{
				inner:     inner,
				modeFn:    func() tunnel.TunnelMode { return tc.mode },
				enabledFn: func() bool { return tc.enabled },
			}
			var ip netip.Addr
			if tc.dstIP != "" {
				ip = netip.MustParseAddr(tc.dstIP)
			}
			pkt := &fakeUDPPacket{}
			wrapper.HandleUDPPacket(pkt, &constant.Metadata{
				DstIP:   ip,
				DstPort: tc.dstPort,
			})
			if pkt.dropped != tc.wantDrop {
				t.Fatalf("dropped=%v, want %v", pkt.dropped, tc.wantDrop)
			}
			wantForwarded := 1
			if tc.wantDrop {
				wantForwarded = 0
			}
			if inner.udpForwarded != wantForwarded {
				t.Fatalf("udpForwarded=%d, want %d", inner.udpForwarded, wantForwarded)
			}
		})
	}
}

type fakeTracker struct {
	constant.Connection
	id     string
	closed bool
}

func (t *fakeTracker) ID() string                     { return t.id }
func (t *fakeTracker) Close() error                   { t.closed = true; return nil }
func (t *fakeTracker) Info() *statistic.TrackerInfo   { return &statistic.TrackerInfo{} }

func TestHandleStopListenerClosesActiveConnections(t *testing.T) {
	isRunning.Store(true)
	tracker := &fakeTracker{id: "test-stop-listener-tracker"}
	statistic.DefaultManager.Join(tracker)
	defer statistic.DefaultManager.Leave(tracker)

	if ok := handleStopListener(); !ok {
		t.Fatal("handleStopListener() = false, want true")
	}
	if isRunning.Load() {
		t.Fatal("isRunning = true after handleStopListener, want false")
	}
	if !tracker.closed {
		t.Fatal("active tracker was not closed by handleStopListener")
	}
}

func TestActiveTunnelImplementsProviderTunnel(t *testing.T) {
	pt, ok := activeTunnel.(cp.Tunnel)
	if !ok {
		t.Fatalf("activeTunnel (%T) does not implement provider.Tunnel", activeTunnel)
	}
	_ = pt.Providers()
	_ = pt.RuleProviders()
	_ = pt.RuleUpdateCallback()
	_ = activeTunnel.(*quicFilterTunnel).Proxies()
}

func TestActiveTunnelIPv6LeakBlock(t *testing.T) {
	tests := []struct {
		name     string
		ipv6On   bool
		dstIP    string
		dstPort  uint16
		wantDrop bool
	}{
		{name: "blocks public IPv6 UDP when ipv6 disabled", ipv6On: false, dstIP: "2606:4700:4700::1111", dstPort: 443, wantDrop: true},
		{name: "allows public IPv6 UDP when ipv6 enabled", ipv6On: true, dstIP: "2606:4700:4700::1111", dstPort: 443, wantDrop: false},
		{name: "allows IPv6 DNS port 53 when ipv6 disabled", ipv6On: false, dstIP: "2606:4700:4700::1111", dstPort: 53, wantDrop: false},
		{name: "allows link-local IPv6 when ipv6 disabled", ipv6On: false, dstIP: "fe80::1", dstPort: 443, wantDrop: false},
		{name: "allows IPv4-mapped IPv6 when ipv6 disabled", ipv6On: false, dstIP: "::ffff:1.1.1.1", dstPort: 443, wantDrop: false},
	}
	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			inner := &fakeTunnel{}
			wrapper := &quicFilterTunnel{
				inner:         inner,
				modeFn:        func() tunnel.TunnelMode { return tunnel.Rule },
				enabledFn:     func() bool { return false },
				ipv6EnabledFn: func() bool { return tc.ipv6On },
			}
			pkt := &fakeUDPPacket{}
			wrapper.HandleUDPPacket(pkt, &constant.Metadata{
				DstIP:   netip.MustParseAddr(tc.dstIP),
				DstPort: tc.dstPort,
			})
			if pkt.dropped != tc.wantDrop {
				t.Fatalf("dropped=%v, want %v", pkt.dropped, tc.wantDrop)
			}
		})
	}
}

func TestHandleValidateConfigMissingFile(t *testing.T) {
	msg := handleValidateConfig("Z:/does-not-exist-longyun-config.yaml")
	if msg == "" {
		t.Fatal("handleValidateConfig() = empty string for missing file, want error message")
	}
}

func TestHandleChangeProxyOutsideLock(t *testing.T) {
	var got string
	handleChangeProxy(`{"group-name":"__missing__","proxy-name":"x"}`, func(res string) {
		// Re-acquiring runLock inside callback proves handleChangeProxy released it first.
		runLock.Lock()
		runLock.Unlock()
		got = res
	})
	if got == "" {
		t.Fatal("expected error for missing group")
	}
}

func TestHomeDirLockAndPathConfinement(t *testing.T) {
	// Save & restore global state so test stays isolated.
	prevLocked := homeDirLocked.Load()
	prevDir := lockedHomeDir
	prevHome := constant.Path.HomeDir()
	prevInit := isInit.Load()
	t.Cleanup(func() {
		homeDirLocked.Store(prevLocked)
		lockedHomeDir = prevDir
		constant.SetHomeDir(prevHome)
		isInit.Store(prevInit)
	})

	homeA := t.TempDir()
	homeB := t.TempDir()
	homeDirLocked.Store(false)
	lockedHomeDir = ""

	initA, _ := json.Marshal(InitParams{HomeDir: homeA, Version: 1})
	if !handleInitClash(string(initA)) {
		t.Fatal("expected initial handleInitClash to succeed")
	}
	initB, _ := json.Marshal(InitParams{HomeDir: homeB, Version: 1})
	if handleInitClash(string(initB)) {
		t.Fatal("expected handleInitClash to refuse changing locked HomeDir")
	}

	// File inside homeA resolves cleanly.
	inside := filepath.Join(homeA, "cfg.yaml")
	if err := os.WriteFile(inside, []byte("port: 7890\n"), 0o600); err != nil {
		t.Fatalf("write inside file: %v", err)
	}
	if _, err := resolveConfinedPath(inside, false); err != nil {
		t.Fatalf("resolveConfinedPath(inside) unexpected err: %v", err)
	}

	// Nested staged temp file inside homeA/tmp resolves and validates cleanly.
	tmpDir := filepath.Join(homeA, "tmp")
	if err := os.MkdirAll(tmpDir, 0o700); err != nil {
		t.Fatalf("mkdir tmp dir: %v", err)
	}
	nested := filepath.Join(tmpDir, "temp123.yaml")
	if err := os.WriteFile(nested, []byte("port: 7890\n"), 0o600); err != nil {
		t.Fatalf("write nested file: %v", err)
	}
	if _, err := resolveConfinedPath(nested, false); err != nil {
		t.Fatalf("resolveConfinedPath(nested) unexpected err: %v", err)
	}
	if msg := handleValidateConfig(nested); msg != "" {
		t.Fatalf("handleValidateConfig(nested) = %q, want empty string", msg)
	}

	// Canonical EvalSymlinks path inside homeA also resolves cleanly.
	homeAReal, err := filepath.EvalSymlinks(homeA)
	if err != nil {
		t.Fatalf("EvalSymlinks(homeA): %v", err)
	}
	canonicalNested := filepath.Join(homeAReal, "tmp", "temp123.yaml")
	if _, err := resolveConfinedPath(canonicalNested, false); err != nil {
		t.Fatalf("resolveConfinedPath(canonicalNested) unexpected err: %v", err)
	}

	// homeA itself must be rejected.
	if _, err := resolveConfinedPath(homeA, false); err == nil {
		t.Fatal("expected resolveConfinedPath to reject HomeDir itself")
	}

	// File outside homeA is rejected.
	outside := filepath.Join(homeB, "secret.yaml")
	if err := os.WriteFile(outside, []byte("port: 7890\n"), 0o600); err != nil {
		t.Fatalf("write outside file: %v", err)
	}
	if _, err := resolveConfinedPath(outside, false); err == nil {
		t.Fatal("expected resolveConfinedPath to reject file outside HomeDir")
	}
	if msg := handleValidateConfig(outside); msg == "" {
		t.Fatal("expected handleValidateConfig to reject file outside HomeDir")
	}
	if _, err := handleGetConfig(outside); err == nil {
		t.Fatal("expected handleGetConfig to reject file outside HomeDir")
	}
}
