package main

import (
	"encoding/json"
	"fmt"
	"net/http"
)

// Chunk is the canonical SSE payload. The browser handler in deep-chat reads
// exactly these three keys. Keep this shape stable: providers are translated
// into it, not the other way around.
type Chunk struct {
	Text  string `json:"text,omitempty"`
	Done  bool   `json:"done,omitempty"`
	Error string `json:"error,omitempty"`
}

func setSSEHeaders(w http.ResponseWriter) {
	header := w.Header()
	header.Set("Content-Type", "text/event-stream")
	header.Set("Cache-Control", "no-cache")
	header.Set("Connection", "keep-alive")
	header.Set("X-Accel-Buffering", "no")
}

func writeSSE(w http.ResponseWriter, controller *http.ResponseController, chunk Chunk) error {
	data, err := json.Marshal(chunk)
	if err != nil {
		return err
	}

	if _, err := fmt.Fprintf(w, "data: %s\n\n", data); err != nil {
		return err
	}

	return controller.Flush()
}
