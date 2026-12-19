package main

import (
	"net"
	"sync/atomic"

	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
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
