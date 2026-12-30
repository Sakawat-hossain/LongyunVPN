package main

import (
	"github.com/metacubex/mihomo/config"
	"io"
	"os"
	"testing"
)

func TestPlayProfile(t *testing.T) {
	cases := []struct {
		body string
		ok   bool
	}{
		{"type: hysteria2", true}, {"type: anytls", true}, {"type: tuic", true},
		{"type: mieru", true}, {"type: vless, tls: true", true}, {"type: vless", false},
		{"type: vless, tls: false", false}, {"type: socks5", false}, {"type: http", false},
		{"type: vmess, cipher: none", false}, {"type: vmess, cipher: auto", true},
		{"type: ss, cipher: none", false}, {"type: ss, cipher: aes-256-gcm", true},
		{"type: unexpected", false},
	}
	for _, c := range cases {
		raw, err := config.UnmarshalRawConfig([]byte("proxies:\n  - {name: demo, " + c.body + "}\n"))
		if err != nil {
			t.Fatal(err)
		}
		if got := checkPlayProfile(raw) == nil; got != c.ok {
			t.Errorf("%s accepted=%v", c.body, got)
		}
	}
	for _, yaml := range []string{"proxies: []", "proxies: [{type: tuic}, {type: http}]", "proxies: [{type: tuic}]\nproxy-providers: {remote: {type: http}}"} {
		r, err := config.UnmarshalRawConfig([]byte(yaml))
		if err != nil || checkPlayProfile(r) == nil {
			t.Errorf("expected policy rejection for %s (%v)", yaml, err)
		}
	}
}

// Run in a compiled test binary with a private test profile on stdin.
// Never echo endpoint details, authentication fields or parser input.
func TestPlaySubscriptionFromStdin(t *testing.T) {
	if os.Getenv("LONGYUN_TEST_STDIN") != "1" {
		t.Skip("no private fixture")
	}
	data, err := io.ReadAll(io.LimitReader(os.Stdin, 5000000))
	if err != nil {
		t.Fatal("cannot read fixture")
	}
	raw, err := config.UnmarshalRawConfig(data)
	if err != nil {
		t.Fatal("invalid subscription document")
	}
	if err := checkPlayProfile(raw); err != nil {
		t.Fatal(err)
	}
	t.Logf("Accepted %d encrypted endpoints", len(raw.Proxy))
}
