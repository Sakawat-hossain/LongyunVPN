package main

import (
	"net"
	"sync/atomic"

	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/tunnel"
)

var (
	_ constant.Tunnel = (*quicFilterTunnel)(nil)
	_ cp.Tunnel       = (*quicFilterTunnel)(nil)
)

var blockQuicEnabled atomic.Bool

func setBlockQuic(enabled bool) {
	blockQuicEnabled.Store(enabled)
}

type quicFilterTunnel struct {
	inner     constant.Tunnel
	modeFn    func() tunnel.TunnelMode
	enabledFn func() bool
}

func newQuicFilterTunnel(inner constant.Tunnel) constant.Tunnel {
	return &quicFilterTunnel{
		inner:     inner,
		modeFn:    tunnel.Mode,
		enabledFn: blockQuicEnabled.Load,
	}
}

func (q *quicFilterTunnel) HandleTCPConn(conn net.Conn, metadata *constant.Metadata) {
	q.inner.HandleTCPConn(conn, metadata)
}

func (q *quicFilterTunnel) HandleUDPPacket(packet constant.UDPPacket, metadata *constant.Metadata) {
	if q.shouldBlockQuic(metadata) {
		packet.Drop()
		return
	}
	q.inner.HandleUDPPacket(packet, metadata)
}

func (q *quicFilterTunnel) NatTable() constant.NatTable {
	return q.inner.NatTable()
}

func (q *quicFilterTunnel) Proxies() map[string]constant.Proxy {
	if p, ok := q.inner.(interface{ Proxies() map[string]constant.Proxy }); ok {
		return p.Proxies()
	}
	return tunnel.Tunnel.Proxies()
}

func (q *quicFilterTunnel) Providers() map[string]cp.ProxyProvider {
	if pt, ok := q.inner.(cp.Tunnel); ok {
		return pt.Providers()
	}
	return tunnel.Tunnel.Providers()
}

func (q *quicFilterTunnel) RuleProviders() map[string]cp.RuleProvider {
	if pt, ok := q.inner.(cp.Tunnel); ok {
		return pt.RuleProviders()
	}
	return tunnel.Tunnel.RuleProviders()
}

func (q *quicFilterTunnel) RuleUpdateCallback() *utils.Callback[cp.RuleProvider] {
	if pt, ok := q.inner.(cp.Tunnel); ok {
		return pt.RuleUpdateCallback()
	}
	return tunnel.Tunnel.RuleUpdateCallback()
}

func (q *quicFilterTunnel) shouldBlockQuic(metadata *constant.Metadata) bool {
	if metadata == nil || !q.enabledFn() {
		return false
	}
	if metadata.DstPort != 443 || q.modeFn() != tunnel.Global {
		return false
	}
	if !metadata.DstIP.IsValid() {
		return true
	}
	return !metadata.DstIP.IsPrivate() &&
		!metadata.DstIP.IsLoopback() &&
		!metadata.DstIP.IsLinkLocalUnicast() &&
		!metadata.DstIP.IsMulticast()
}

var activeTunnel = newQuicFilterTunnel(tunnel.Tunnel)
