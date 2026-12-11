package main

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"strings"
	"time"
)

// SessionSetup is the provider configuration for one stream attempt. Rails owns
// the values (it cached them in ConfigCache); the struct exists only in memory.
type SessionSetup struct {
	Provider        string
	Model           string
	APIKey          string
	BaseURL         string
	SystemPrompt    string
	MaxOutputTokens int
	Temperature     float64
	OnUsage         func(usage Usage)
}

// Principal is the verified employee/company Rails returned for a token.
type Principal struct {
	EmployeeID string `json:"employee_id"`
	CompanyID  string `json:"company_id"`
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

// Authorize trades the verified browser token for the current employee/company
// state. It carries no conversation: Rails only confirms the employee still
// belongs to the company, the company is not suspended, and AI is configured.
func (c *ControlPlane) Authorize(ctx context.Context, token string) (*Principal, error) {
	request, err := http.NewRequestWithContext(
		ctx,
		http.MethodPost,
		c.baseURL+"/internal/ai/chat_authorize",
		nil,
	)
	if err != nil {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}

	request.Header.Set("Accept", "application/json")
	request.Header.Set("X-Internal-Auth", c.internalSecret)
	request.Header.Set("Authorization", "Bearer "+token)

	body, statusCode, err := c.do(request)
	if err != nil {
		return nil, err
	}
	if statusCode != http.StatusOK {
		return nil, c.errorFrom(statusCode, body)
	}

	var principal Principal
	if err := json.Unmarshal(body, &principal); err != nil || principal.EmployeeID == "" || principal.CompanyID == "" {
		return nil, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}

	return &principal, nil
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

	body, statusCode, err := c.do(request)
	if err != nil {
		return nil, err
	}
	if statusCode != http.StatusOK {
		return nil, c.errorFrom(statusCode, body)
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

func (c *ControlPlane) do(request *http.Request) ([]byte, int, error) {
	response, err := c.client.Do(request)
	if err != nil {
		return nil, 0, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}
	defer response.Body.Close()

	body, err := io.ReadAll(io.LimitReader(response.Body, 1<<20))
	if err != nil {
		return nil, 0, &controlPlaneError{status: http.StatusBadGateway, message: "The AI assistant is unavailable."}
	}

	return body, response.StatusCode, nil
}

func (c *ControlPlane) errorFrom(statusCode int, body []byte) error {
	message := "The AI assistant is unavailable."
	var payload apiError
	if json.Unmarshal(body, &payload) == nil && len(payload.Errors) > 0 {
		message = payload.Errors[0]
	}

	status := http.StatusBadGateway
	switch statusCode {
	case http.StatusForbidden, http.StatusServiceUnavailable:
		status = statusCode
	}

	return &controlPlaneError{status: status, message: message}
}

func providerStatus(err error) (int, string) {
	var controlErr *controlPlaneError
	if errors.As(err, &controlErr) {
		return controlErr.status, controlErr.message
	}

	return http.StatusBadGateway, "The AI assistant is unavailable."
}
