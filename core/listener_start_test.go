package main

import (
	"encoding/json"
	"github.com/metacubex/mihomo/config"
	"net"
	"testing"

	"github.com/metacubex/mihomo/listener"
)

func TestStartRequiresLoadedProfile(t *testing.T) {
	prev, running := currentConfig, isRunning.Load()
	defer func() { currentConfig = prev; isRunning.Store(running) }()
	currentConfig = nil
	isRunning.Store(false)
	if handleStartListener() || isRunning.Load() {
		t.Fatal("reported a running service without a profile")
	}
}

func TestStartedListeners(t *testing.T) {
	for _, tc := range []struct {
		name                     string
		port, bound              int
		requiresTun, tunUp, want bool
	}{
		{"proxy", 7890, 7890, false, false, true},
		{"mixed and TUN", 7890, 7890, true, true, true},
		{"only TUN", 0, 0, true, true, true},
		{"failed TUN", 7890, 7890, true, false, false},
		{"missing proxy port", 7890, 0, true, true, false},
		{"stale proxy port", 7890, 7891, false, false, false},
	} {
		t.Run(tc.name, func(t *testing.T) {
			ports := &listener.Ports{MixedPort: tc.bound}
			err := checkStartedListeners(tc.port, ports, tc.requiresTun, tc.tunUp)
			if (err == nil) != tc.want {
				t.Fatalf("wanted success=%v, got %v", tc.want, err)
			}
		})
	}
}

func TestLivePortUpdateRollback(t *testing.T) {
	prev := currentConfig
	defer func() { handleStopListener(); currentConfig = prev }()
	free, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	oldPort := free.Addr().(*net.TCPAddr).Port
	free.Close()
	currentConfig = &config.Config{General: &config.General{}}
	currentConfig.General.MixedPort = oldPort
	if !handleStartListener() {
		t.Fatal("expected a working loopback listener")
	}
	blocker, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer blocker.Close()
	nextPort := blocker.Addr().(*net.TCPAddr).Port
	data, _ := json.Marshal(UpdateParams{MixedPort: &nextPort})
	if handleUpdateConfig(data) == "" {
		t.Fatal("reported success with TCP port in use")
	}
	if !isRunning.Load() || listener.GetPorts().MixedPort != oldPort || currentConfig.General.MixedPort != oldPort {
		t.Fatal("failed to restore previous port and configuration")
	}
	blocker.Close()
	if msg := handleUpdateConfig(data); msg != "" || listener.GetPorts().MixedPort != nextPort {
		t.Fatalf("retry failed: %s", msg)
	}
}

func TestMixedUDPConflictRejectsStart(t *testing.T) {
	prev := currentConfig
	defer func() { handleStopListener(); currentConfig = prev }()
	blocker, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer blocker.Close()
	currentConfig = &config.Config{General: &config.General{}}
	currentConfig.General.MixedPort = blocker.LocalAddr().(*net.UDPAddr).Port
	if handleStartListener() || isRunning.Load() || listener.GetPorts().MixedPort != 0 {
		t.Fatal("reported success after failed UDP bind")
	}
}
