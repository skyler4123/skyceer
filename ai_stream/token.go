package main

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"errors"
	"strings"
	"time"
)

// tokenVersion and tokenAudience mirror Ai::Chat::Token in Rails.
const (
	tokenVersion  = "v2"
	tokenAudience = "ai-chat"
)

// Claims are the verified contents of a chat token. EmployeeID and
// CompanyID are strings because Rails identifiers are UUIDs. Chat belongs
// to the company, so the token carries no login user subject.
type Claims struct {
	Audience   string `json:"aud"`
	EmployeeID     string `json:"emp"`
	CompanyID      string `json:"cid"`
	ConversationID string `json:"conv"`
	Language       string `json:"lang"`
	IssuedAt   int64  `json:"iat"`
	ExpiresAt  int64  `json:"exp"`
	JTI        string `json:"jti"`
}

var errInvalidToken = errors.New("invalid token")

// verifyToken accepts only the canonical v2 format, checks the HMAC before
// parsing the payload, then enforces the audience, expiry, and required claims.
// Every failure returns the same error so callers cannot distinguish causes.
func verifyToken(token, secret string, now time.Time) (*Claims, error) {
	parts := strings.Split(token, ".")
	if len(parts) != 3 || parts[0] != tokenVersion || parts[1] == "" || parts[2] == "" {
		return nil, errInvalidToken
	}

	payload, err := base64.RawURLEncoding.DecodeString(parts[1])
	if err != nil {
		return nil, errInvalidToken
	}

	provided, err := hex.DecodeString(parts[2])
	if err != nil {
		return nil, errInvalidToken
	}

	expected := signPayload(parts[1], secret)
	if !hmac.Equal(provided, expected) {
		return nil, errInvalidToken
	}

	var claims Claims
	if err := json.Unmarshal(payload, &claims); err != nil {
		return nil, errInvalidToken
	}

	if claims.Audience != tokenAudience ||
		claims.ExpiresAt <= now.Unix() ||
		claims.EmployeeID == "" ||
		claims.CompanyID == "" ||
		claims.JTI == "" {
		return nil, errInvalidToken
	}

	return &claims, nil
}

func signPayload(payload, secret string) []byte {
	mac := hmac.New(sha256.New, []byte(secret))
	mac.Write([]byte(payload))
	return mac.Sum(nil)
}
