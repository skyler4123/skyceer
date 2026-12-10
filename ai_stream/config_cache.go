package main

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"sync"
	"time"
)

const defaultConfigTTL = 10 * time.Minute

// SessionConfig is the provider configuration Rails owns. It exists only in
// the streamer's memory; the API key is never serialized into a status
// response or a log line.
type SessionConfig struct {
	Provider        string  `json:"provider"`
	Model           string  `json:"model"`
	APIKey          string  `json:"api_key"`
	BaseURL         string  `json:"base_url"`
	MaxOutputTokens int     `json:"max_output_tokens"`
	Temperature     float64 `json:"temperature"`
	Fingerprint     string  `json:"config_version"`
}

// ConfigSnapshot is the key-free view the admin page and status endpoint see.
type ConfigSnapshot struct {
	Configured  bool      `json:"configured"`
	Provider    string    `json:"provider"`
	Model       string    `json:"model"`
	Fingerprint string    `json:"key_fingerprint"`
	RefreshedAt time.Time `json:"config_refreshed_at"`
	LastError   string    `json:"last_error,omitempty"`
}

// ConfigCache holds the provider configuration in memory. A stale refresh keeps
// the last good configuration so a Rails blip does not stop answers; only a
// cache that was never configured returns an error.
type ConfigCache struct {
	plane *ControlPlane
	ttl   time.Duration
	now   func() time.Time

	mu          sync.Mutex
	config      SessionConfig
	configured  bool
	refreshedAt time.Time
	lastError   string
}

func NewConfigCache(plane *ControlPlane, ttl time.Duration) *ConfigCache {
	if ttl <= 0 {
		ttl = defaultConfigTTL
	}

	return &ConfigCache{plane: plane, ttl: ttl, now: time.Now}
}

func (c *ConfigCache) Get(ctx context.Context) (SessionConfig, error) {
	c.mu.Lock()
	defer c.mu.Unlock()

	if c.configured && c.now().Sub(c.refreshedAt) < c.ttl {
		return c.config, nil
	}

	return c.pull(ctx, c.configured)
}

// ForceRefresh bypasses the TTL: used on a provider 401/403 and by the admin
// connection check so a rotated key is picked up immediately.
func (c *ConfigCache) ForceRefresh(ctx context.Context) (SessionConfig, error) {
	c.mu.Lock()
	defer c.mu.Unlock()

	return c.pull(ctx, false)
}

func (c *ConfigCache) Snapshot() ConfigSnapshot {
	c.mu.Lock()
	defer c.mu.Unlock()

	return ConfigSnapshot{
		Configured:  c.configured,
		Provider:    c.config.Provider,
		Model:       c.config.Model,
		Fingerprint: c.config.Fingerprint,
		RefreshedAt: c.refreshedAt,
		LastError:   c.lastError,
	}
}

func (c *ConfigCache) pull(ctx context.Context, keepOnError bool) (SessionConfig, error) {
	config, err := c.plane.RuntimeConfig(ctx)
	if err != nil {
		c.lastError = err.Error()
		if keepOnError && c.configured {
			return c.config, nil
		}

		return SessionConfig{}, err
	}

	if config.MaxOutputTokens <= 0 {
		config.MaxOutputTokens = 2048
	}
	if config.Fingerprint == "" {
		config.Fingerprint = fingerprint(config.APIKey)
	}

	c.config = *config
	c.configured = true
	c.refreshedAt = c.now()
	c.lastError = ""

	return c.config, nil
}

func fingerprint(key string) string {
	sum := sha256.Sum256([]byte(key))
	return hex.EncodeToString(sum[:])[:8]
}
