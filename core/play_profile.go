package main

import (
	"errors"
	"fmt"
	"strings"
	"sync/atomic"

	"github.com/metacubex/mihomo/config"
)

// Enabled by both Android startup paths. Re-init cannot relax this policy.
var playStorePolicy atomic.Bool

func checkPlayProfile(raw *config.RawConfig) error {
	if raw == nil || len(raw.Proxy) == 0 {
		return errors.New("This VPN profile has no encrypted servers")
	}
	// A remote provider can change after validation without a new setup.
	if len(raw.ProxyProvider) > 0 {
		return errors.New("Use a subscription with embedded VPN servers on Google Play")
	}
	for i, p := range raw.Proxy {
		if !encryptedPlayServer(p) {
			return fmt.Errorf("Server %d requires a supported encrypted VPN transport", i+1)
		}
	}
	return nil
}

func encryptedPlayServer(p map[string]any) bool {
	kind, _ := p["type"].(string)
	cipher, _ := p["cipher"].(string)
	switch kind {
	case "hysteria", "hysteria2", "tuic", "trojan", "anytls", "wireguard", "mieru", "ssh", "snell":
		return true
	case "vless":
		return p["tls"] == true
	case "vmess":
		switch strings.ToLower(cipher) {
		case "auto", "aes-128-gcm", "chacha20-poly1305":
			return true
		}
		return p["tls"] == true
	case "ss":
		switch strings.ToLower(cipher) {
		case "aes-128-gcm", "aes-192-gcm", "aes-256-gcm", "chacha20-ietf-poly1305", "xchacha20-ietf-poly1305",
			"2022-blake3-aes-128-gcm", "2022-blake3-aes-256-gcm", "2022-blake3-chacha20-poly1305":
			return true
		}
	}
	return false
}
