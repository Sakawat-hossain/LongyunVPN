//go:build windows && !cgo

package main

import (
	"context"
	"io"
	"time"

	"github.com/Microsoft/go-winio"
)

const (
	pipeGenericRead  = 0x80000000
	pipeGenericWrite = 0x40000000
)

func dial(path string) (io.ReadWriteCloser, error) {
	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
	defer cancel()
	return winio.DialPipeAccessImpLevel(
		ctx,
		path,
		pipeGenericRead|pipeGenericWrite,
		winio.PipeImpLevelAnonymous,
	)
}
