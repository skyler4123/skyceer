package sse

import (
	"encoding/json"
	"fmt"
	"net/http"
)

// Writer frames JSON events for a Server-Sent Events response.
type Writer struct {
	writer  http.ResponseWriter
	flusher http.Flusher
}

// New sets the SSE headers and returns a writer. It fails if the underlying
// response cannot flush.
func New(w http.ResponseWriter) (*Writer, error) {
	flusher, ok := w.(http.Flusher)
	if !ok {
		return nil, fmt.Errorf("response writer does not implement http.Flusher")
	}

	headers := w.Header()
	headers.Set("Content-Type", "text/event-stream")
	headers.Set("Cache-Control", "no-cache")
	headers.Set("Connection", "keep-alive")
	headers.Set("X-Accel-Buffering", "no")
	flusher.Flush()

	return &Writer{writer: w, flusher: flusher}, nil
}

// Event encodes v as one JSON `data:` frame and flushes it.
func (w *Writer) Event(v any) error {
	payload, err := json.Marshal(v)
	if err != nil {
		return err
	}
	if _, err := fmt.Fprintf(w.writer, "data: %s\n\n", payload); err != nil {
		return err
	}
	w.flusher.Flush()
	return nil
}

// Comment sends an SSE comment, used as a heartbeat while a provider is quiet.
func (w *Writer) Comment(text string) error {
	if _, err := fmt.Fprintf(w.writer, ": %s\n\n", text); err != nil {
		return err
	}
	w.flusher.Flush()
	return nil
}
