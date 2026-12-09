package main

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestWriteSSEWritesCanonicalEvent(t *testing.T) {
	recorder := httptest.NewRecorder()
	setSSEHeaders(recorder)
	controller := http.NewResponseController(recorder)

	if err := writeSSE(recorder, controller, Chunk{Text: "hello"}); err != nil {
		t.Fatalf("writeSSE: %v", err)
	}

	body := recorder.Body.String()
	if body != "data: {\"text\":\"hello\"}\n\n" {
		t.Fatalf("unexpected SSE body: %q", body)
	}
	if recorder.Header().Get("Content-Type") != "text/event-stream" {
		t.Fatal("missing SSE content type")
	}
}

func TestWriteSSEWritesDone(t *testing.T) {
	recorder := httptest.NewRecorder()
	controller := http.NewResponseController(recorder)

	if err := writeSSE(recorder, controller, Chunk{Done: true}); err != nil {
		t.Fatalf("writeSSE: %v", err)
	}

	if !strings.Contains(recorder.Body.String(), `{"done":true}`) {
		t.Fatalf("unexpected SSE body: %q", recorder.Body.String())
	}
}

func TestSetSSEHeaders(t *testing.T) {
	recorder := httptest.NewRecorder()
	setSSEHeaders(recorder)

	if got := recorder.Header().Get("X-Accel-Buffering"); got != "no" {
		t.Fatalf("X-Accel-Buffering = %q", got)
	}
	if got := recorder.Header().Get("Cache-Control"); got != "no-cache" {
		t.Fatalf("Cache-Control = %q", got)
	}
}
