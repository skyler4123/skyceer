package sse

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestWriterSetsHeadersAndFramesEvents(t *testing.T) {
	recorder := httptest.NewRecorder()
	writer, err := New(recorder)
	if err != nil {
		t.Fatalf("New: %v", err)
	}
	if err := writer.Event(map[string]any{"text": "hello", "done": false}); err != nil {
		t.Fatalf("Event: %v", err)
	}

	if got := recorder.Header().Get("Content-Type"); got != "text/event-stream" {
		t.Fatalf("content type = %q", got)
	}
	if got := recorder.Header().Get("Cache-Control"); got != "no-cache" {
		t.Fatalf("cache control = %q", got)
	}
	if body := recorder.Body.String(); body != "data: {\"done\":false,\"text\":\"hello\"}\n\n" {
		t.Fatalf("body = %q", body)
	}
}

func TestWriterComment(t *testing.T) {
	recorder := httptest.NewRecorder()
	writer, _ := New(recorder)
	if err := writer.Comment("ping"); err != nil {
		t.Fatalf("Comment: %v", err)
	}

	if body := recorder.Body.String(); body != ": ping\n\n" {
		t.Fatalf("body = %q", body)
	}
}

func TestWriterRequiresFlusher(t *testing.T) {
	if _, err := New(nonFlusherWriter{}); err == nil || !strings.Contains(err.Error(), "Flusher") {
		t.Fatalf("expected flusher error, got %v", err)
	}
}

type nonFlusherWriter struct{}

func (nonFlusherWriter) Header() http.Header       { return http.Header{} }
func (nonFlusherWriter) Write([]byte) (int, error) { return 0, nil }
func (nonFlusherWriter) WriteHeader(int)           {}
