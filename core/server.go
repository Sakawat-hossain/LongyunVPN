//go:build !cgo

package main

import (
	"encoding/binary"
	"encoding/json"
	"io"
	"sync"
	"time"
)

var (
	conn   io.ReadWriteCloser
	connMu sync.Mutex
)

func (result ActionResult) send() {
	data, err := result.Json()
	if err != nil {
		logError("ActionResult marshal error: method=%s id=%s err=%v", result.Method, result.Id, err)
		return
	}
	send(data)
}

func sendMessage(message Message) {
	result := ActionResult{
		Method: messageMethod,
		Data:   message,
	}
	result.send()
}

func writeFrame(w io.Writer, data []byte) error {
	frame := make([]byte, 4+len(data))
	binary.LittleEndian.PutUint32(frame, uint32(len(data)))
	copy(frame[4:], data)
	_, err := w.Write(frame)
	return err
}

const maxIPCFrameSize = 32 * 1024 * 1024 // 32 MiB

func readFrame(r io.Reader) ([]byte, error) {
	lenBuf := make([]byte, 4)
	if _, err := io.ReadFull(r, lenBuf); err != nil {
		return nil, err
	}
	length := binary.LittleEndian.Uint32(lenBuf)
	if length > maxIPCFrameSize {
		return nil, io.ErrShortBuffer
	}
	data := make([]byte, length)
	if _, err := io.ReadFull(r, data); err != nil {
		return nil, err
	}
	return data, nil
}

func send(data []byte) {
	connMu.Lock()
	defer connMu.Unlock()
	if conn == nil {
		logError("send conn nil")
		return
	}
	if err := writeFrame(conn, data); err != nil {
		logError("server write error: %v", err)
	}
}

func startServer(arg string) {
	var c io.ReadWriteCloser
	var err error
	const maxDialAttempts = 25
	for attempt := 1; attempt <= maxDialAttempts; attempt++ {
		c, err = dial(arg)
		if err == nil {
			break
		}
		if attempt < maxDialAttempts {
			time.Sleep(100 * time.Millisecond)
		}
	}
	if err != nil {
		logError("server dial failed after %d attempts: %v", maxDialAttempts, err)
		return
	}

	connMu.Lock()
	conn = c
	connMu.Unlock()

	defer func() {
		connMu.Lock()
		if conn == c {
			conn = nil
		}
		connMu.Unlock()
		_ = c.Close()
	}()

	for {
		data, err := readFrame(c)
		if err != nil {
			if err != io.EOF {
				logError("server read error: %v", err)
			}
			return
		}
		var action = &Action{}

		err = json.Unmarshal(data, action)

		if err != nil {
			logError("server unmarshal error: %v (data: %q)", err, data)
			continue
		}

		result := ActionResult{
			Id:     action.Id,
			Method: action.Method,
		}

		go handleAction(action, result)
	}
}

func nextHandle(action *Action, result ActionResult) bool {
	return false
}
