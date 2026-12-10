package main

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"strings"
	"time"
)

// SessionSetup is the per-stream configuration Rails owns. The provider key is
// deliberately absent from every browser response; this struct exists only in
// memory for one stream.
type SessionSetup struct {
	Provider        string  `json:"provider"`
	Model           string  `json:"model"`
	APIKey          string  `json:"api_key"`
	BaseURL         string  `json:"base_url"`
	SystemPrompt    string  `json:"system_prompt"`
	MaxOutputTokens int     `json:"max_output_tokens"`
	Temperature     float64 `json:"temperature"`
	UserID          string  `json:"user_id"`
	CompanyID       string  `json:"company_id"`
}

type apiError struct {
	Errors []string `json:"errors"`
}

// controlPlaneError carries a safe message and the status Rails returned.
type controlPlaneError struct {
	status  int
	message string
}

func (e *controlPlaneError) Error() string { return e.message }

type ControlPlane struct {
	baseURL        string
	internalSecret string
	configSecret   string
	client         *http.Client
}

func NewControlPlane(baseURL, internalSecret, configSecret string) *ControlPlane {
	return &ControlPlane{
		baseURL:        strings.TrimRight(baseURL, "/"),
		internalSecret: internalSecret,
		configSecret:   configSecret,
		client:         &http.Client{Timeout: 10 * time.Second},
	}
}

// RuntimeConfig pulls the provider key, model, and limits Rails owns. The
// streamer caches the result in memory; it is re-pulled on boot, on a provider
// 401/403, on the cache TTL, and before an admin connection check.
func (c *ControlPlane) RuntimeConfig(ctx context.Context) (*SessionConfig, error) {
	request, err := http.NewRequestWithContext(
		ctx,
		http.MethodGet,
		c.baseURL+"/internal/ai/runtime_config",
		nil,
	)
	if err != nil {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}

	request.Header.Set("Accept", "application/json")
	request.Header.Set("X-Internal-Auth", c.internalSecret)
	request.Header.Set("X-Config-Auth", c.configSecret)

	response, err := c.client.Do(request)
	if err != nil {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}
	defer response.Body.Close()

	body, err := io.ReadAll(io.LimitReader(response.Body, 1<<20))
	if err != nil {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}

	if response.StatusCode != http.StatusOK {
		message := "The AI assistant is unavailable."
		var payload apiError
		if json.Unmarshal(body, &payload) == nil && len(payload.Errors) > 0 {
			message = payload.Errors[0]
		}

		status := http.StatusBadGateway
		if response.StatusCode == http.StatusServiceUnavailable {
			status = response.StatusCode
		}

		return nil, &controlPlaneError{status: status, message: message}
	}

	var config SessionConfig
	if err := json.Unmarshal(body, &config); err != nil {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}

	if config.Provider == "" || config.Model == "" || config.APIKey == "" || config.BaseURL == "" {
		return nil, &controlPlaneError{status: http.StatusServiceUnavailable, message: "AI is not configured."}
	}

	if config.MaxOutputTokens <= 0 {
		config.MaxOutputTokens = 2048
	}

	return &config, nil
}

// Fetch trades a verified browser token and the conversation for the provider
// configuration. There is no cache on purpose: the provider key is held only
// for this stream. Rails uses the conversation to compose the documentation
// prompt, so this call is a POST with the messages the stream is about to send.
func (c *ControlPlane) Fetch(ctx context.Context, token string, messages []Message) (*SessionSetup, error) {
	if messages == nil {
		messages = []Message{}
	}

	payload, err := json.Marshal(struct {
		Messages []Message `json:"messages"`
	}{Messages: messages})
	if err != nil {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}

	request, err := http.NewRequestWithContext(
		ctx,
		http.MethodPost,
		c.baseURL+"/internal/ai/chat_config",
		bytes.NewReader(payload),
	)
	if err != nil {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}

	request.Header.Set("Content-Type", "application/json")
	request.Header.Set("Accept", "application/json")
	request.Header.Set("X-Internal-Auth", c.internalSecret)
	request.Header.Set("Authorization", "Bearer "+token)

	response, err := c.client.Do(request)
	if err != nil {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}
	defer response.Body.Close()

	body, err := io.ReadAll(io.LimitReader(response.Body, 1<<20))
	if err != nil {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}

	if response.StatusCode != http.StatusOK {
		message := "The AI assistant is unavailable."
		var payload apiError
		if json.Unmarshal(body, &payload) == nil && len(payload.Errors) > 0 {
			message = payload.Errors[0]
		}

		status := http.StatusBadGateway
		if response.StatusCode == http.StatusServiceUnavailable || response.StatusCode == http.StatusForbidden {
			status = response.StatusCode
		}

		return nil, &controlPlaneError{status: status, message: message}
	}

	var setup SessionSetup
	if err := json.Unmarshal(body, &setup); err != nil {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}

	if setup.Provider == "" || setup.Model == "" || setup.APIKey == "" || setup.BaseURL == "" {
		return nil, &controlPlaneError{status: http.StatusServiceUnavailable, message: "AI is not configured."}
	}

	if setup.MaxOutputTokens <= 0 {
		setup.MaxOutputTokens = 2048
	}

	return &setup, nil
}

func providerStatus(err error) (int, string) {
	var controlErr *controlPlaneError
	if errors.As(err, &controlErr) {
		return controlErr.status, controlErr.message
	}

	return http.StatusBadGateway, "The AI assistant is unavailable."
}
