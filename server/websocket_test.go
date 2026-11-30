// Copyright 2026 The MathWorks, Inc.

package main

import (
	"encoding/base64"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/gorilla/websocket"
)

// startWSTestServer starts a server exposing the WebSocket endpoint and
// returns a connected client.
func startWSTestServer(t *testing.T) (*httptest.Server, *websocket.Conn) {
	t.Helper()
	manager := NewSessionManager(defaultShell())
	handler := NewAPIHandler(integrationToken, manager)
	mux := http.NewServeMux()
	mux.HandleFunc("/api/ws", handler.HandleWebSocket)
	srv := httptest.NewServer(mux)

	url := "ws" + strings.TrimPrefix(srv.URL, "http") + "/api/ws?token=" + integrationToken
	conn, _, err := websocket.DefaultDialer.Dial(url, nil)
	if err != nil {
		srv.Close()
		t.Fatalf("dial websocket: %v", err)
	}
	t.Cleanup(func() {
		conn.Close()
		srv.Close()
	})
	return srv, conn
}

// wsWaitFor reads messages until pred returns true or the timeout expires.
func wsWaitFor(t *testing.T, conn *websocket.Conn, timeout time.Duration, pred func(wsMessage) bool) wsMessage {
	t.Helper()
	deadline := time.Now().Add(timeout)
	for time.Now().Before(deadline) {
		conn.SetReadDeadline(deadline)
		var msg wsMessage
		if err := conn.ReadJSON(&msg); err != nil {
			t.Fatalf("read websocket: %v", err)
		}
		if pred(msg) {
			return msg
		}
	}
	t.Fatalf("timed out waiting for websocket message")
	return wsMessage{}
}

// wsCreate creates a session over the WebSocket and returns its ID.
func wsCreate(t *testing.T, conn *websocket.Conn, cols, rows uint16) string {
	t.Helper()
	if err := conn.WriteJSON(wsMessage{Type: "create", Cols: cols, Rows: rows}); err != nil {
		t.Fatalf("send create: %v", err)
	}
	msg := wsWaitFor(t, conn, 5*time.Second, func(m wsMessage) bool { return m.Type == "created" })
	return msg.ID
}

// wsOutputUntil collects decoded output for session id until it contains
// want, returning everything collected.
func wsOutputUntil(t *testing.T, conn *websocket.Conn, id, want string, timeout time.Duration) string {
	t.Helper()
	var out strings.Builder
	deadline := time.Now().Add(timeout)
	for time.Now().Before(deadline) {
		conn.SetReadDeadline(deadline)
		var msg wsMessage
		if err := conn.ReadJSON(&msg); err != nil {
			break
		}
		if msg.Type != "output" || msg.ID != id {
			continue
		}
		b, _ := base64.StdEncoding.DecodeString(msg.Data)
		out.Write(b)
		if strings.Contains(out.String(), want) {
			return out.String()
		}
	}
	t.Fatalf("session %s output never contained %q; got %q", id, want, out.String())
	return ""
}

// wsProbeSize asks session id for its PTY size over the WebSocket.
func wsProbeSize(t *testing.T, conn *websocket.Conn, id string) (int, int) {
	t.Helper()
	conn.WriteJSON(wsMessage{Type: "input", ID: id, Data: sizeProbeInput()})
	var out strings.Builder
	deadline := time.Now().Add(10 * time.Second)
	for time.Now().Before(deadline) {
		conn.SetReadDeadline(deadline)
		var msg wsMessage
		if err := conn.ReadJSON(&msg); err != nil {
			break
		}
		if msg.Type != "output" || msg.ID != id {
			continue
		}
		b, _ := base64.StdEncoding.DecodeString(msg.Data)
		out.Write(b)
		if rows, cols, ok := parseProbedSize(out.String()); ok {
			return rows, cols
		}
	}
	t.Fatalf("no size output from session %s; got %q", id, out.String())
	return 0, 0
}

func TestWebSocket_CreateUsesRequestedSize(t *testing.T) {
	_, conn := startWSTestServer(t)

	id := wsCreate(t, conn, 132, 40)
	if rows, cols := wsProbeSize(t, conn, id); rows != 40 || cols != 132 {
		t.Errorf("PTY size = %dx%d, want 40x132", rows, cols)
	}
}

func TestWebSocket_CreateDefaultsTo80x24(t *testing.T) {
	_, conn := startWSTestServer(t)

	id := wsCreate(t, conn, 0, 0)
	if rows, cols := wsProbeSize(t, conn, id); rows != 24 || cols != 80 {
		t.Errorf("PTY size = %dx%d, want 24x80", rows, cols)
	}
}
