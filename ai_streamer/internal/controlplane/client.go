package controlplane

import (
	"context"
	"crypto/hmac"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strconv"
	"strings"
	"sync"
	"time"

	"skyceer/ai_streamer/internal/providers"
)

// ErrNotConfigured means Rails has no Gemini key or synced File Search store.
var ErrNotConfigured = errors.New("assistant not configured")

type cacheEntry struct {
	setup   providers.SessionSetup
	expires time.Time
}

// Client calls Rails' HMAC-protected setup endpoint.
type Client struct {
	baseURL string
	secret  string
	ttl     time.Duration
	http    *http.Client

	mu    sync.Mutex
	cache map[string]cacheEntry
}

// New builds a client with a 5-second request timeout.
func New(baseURL, secret string, ttl time.Duration) *Client {
	return &Client{
		baseURL: strings.TrimRight(baseURL, "/"),
		secret:  secret,
		ttl:     ttl,
		http:    &http.Client{Timeout: 5 * time.Second},
		cache:   make(map[string]cacheEntry),
	}
}

// Setup returns the Gemini setup for a session, cached for the configured TTL.
func (c *Client) Setup(ctx context.Context, sessionID string) (providers.SessionSetup, error) {
	now := time.Now()
	c.mu.Lock()
	if entry, ok := c.cache[sessionID]; ok && entry.expires.After(now) {
		c.mu.Unlock()
		return entry.setup, nil
	}
	c.mu.Unlock()

	path := "/internal/ai/sessions/" + url.PathEscape(sessionID)
	timestamp := strconv.FormatInt(now.Unix(), 10)
	signature := signatureFor(c.secret, timestamp, http.MethodGet, path, "")

	request, err := http.NewRequestWithContext(ctx, http.MethodGet, c.baseURL+path, nil)
	if err != nil {
		return providers.SessionSetup{}, err
	}
	request.Header.Set("X-Internal-Timestamp", timestamp)
	request.Header.Set("X-Internal-Signature", signature)
	request.Header.Set("Accept", "application/json")

	response, err := c.http.Do(request)
	if err != nil {
		return providers.SessionSetup{}, fmt.Errorf("setup request failed: %w", err)
	}
	defer response.Body.Close()
	body, _ := io.ReadAll(io.LimitReader(response.Body, 1<<20))

	if response.StatusCode == http.StatusServiceUnavailable {
		return providers.SessionSetup{}, ErrNotConfigured
	}
	if response.StatusCode != http.StatusOK {
		return providers.SessionSetup{}, fmt.Errorf("setup request returned HTTP %d", response.StatusCode)
	}

	var setup providers.SessionSetup
	if err := json.Unmarshal(body, &setup); err != nil {
		return providers.SessionSetup{}, fmt.Errorf("setup response invalid: %w", err)
	}

	c.mu.Lock()
	c.cache[sessionID] = cacheEntry{setup: setup, expires: now.Add(c.ttl)}
	c.mu.Unlock()

	return setup, nil
}

func signatureFor(secret, timestamp, method, path, body string) string {
	digest := sha256.Sum256([]byte(body))
	mac := hmac.New(sha256.New, []byte(secret))
	mac.Write([]byte(timestamp + "\n" + method + "\n" + path + "\n" + hex.EncodeToString(digest[:])))
	return hex.EncodeToString(mac.Sum(nil))
}
