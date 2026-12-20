//go:build !cgo && !windows

package main

import (
	"fmt"
	"io"
	"net"
	"path/filepath"
)

func dial(arg string) (io.ReadWriteCloser, error) {
	if arg == "" || !filepath.IsAbs(arg) {
		return nil, fmt.Errorf("invalid unix socket path: %q", arg)
	}
	return net.Dial("unix", arg)
}
