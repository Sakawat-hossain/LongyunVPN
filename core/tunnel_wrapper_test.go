package main

import (
	"net"
	"net/netip"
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
