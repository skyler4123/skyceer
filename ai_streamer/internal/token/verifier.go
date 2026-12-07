package token

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"strings"
	"time"
)

// Audience is the only audience the streamer accepts.
const Audience = "ai-stream"

// Claims is the verified JWT payload.
type Claims struct {
	Sub        string `json:"sub"`
	CompanyID  string `json:"company_id"`
	EmployeeID string `json:"employee_id"`
	SessionID  string `json:"session_id"`
	TabID      string `json:"tab_id"`
	Audience   string `json:"aud"`
	Iat        int64  `json:"iat"`
	Exp        int64  `json:"exp"`
	JTI        string `json:"jti"`
}

// ErrInvalidToken is returned for any malformed, unsigned, expired, or
// incomplete token.
var ErrInvalidToken = errors.New("invalid token")

// Verify checks the HS256 signature, audience, expiry, and required claims
// before the caller reads a request body.
func Verify(raw, secret string, now time.Time) (Claims, error) {
	parts := strings.Split(raw, ".")
	if len(parts) != 3 || secret == "" {
		return Claims{}, ErrInvalidToken
	}

	headerBytes, err := base64.RawURLEncoding.DecodeString(parts[0])
	if err != nil {
		return Claims{}, ErrInvalidToken
	}
	var header struct {
		Alg string `json:"alg"`
	}
	if err := json.Unmarshal(headerBytes, &header); err != nil || header.Alg != "HS256" {
		return Claims{}, ErrInvalidToken
	}

	unsigned := parts[0] + "." + parts[1]
	mac := hmac.New(sha256.New, []byte(secret))
	mac.Write([]byte(unsigned))
	expected := mac.Sum(nil)
	actual, err := base64.RawURLEncoding.DecodeString(parts[2])
	if err != nil || !hmac.Equal(expected, actual) {
		return Claims{}, ErrInvalidToken
	}

	payloadBytes, err := base64.RawURLEncoding.DecodeString(parts[1])
	if err != nil {
		return Claims{}, ErrInvalidToken
	}
	var claims Claims
	if err := json.Unmarshal(payloadBytes, &claims); err != nil {
		return Claims{}, ErrInvalidToken
	}

	if claims.Audience != Audience {
		return Claims{}, ErrInvalidToken
	}
	if claims.Exp <= now.Unix() {
		return Claims{}, ErrInvalidToken
	}
	if claims.Sub == "" || claims.CompanyID == "" || claims.EmployeeID == "" ||
		claims.SessionID == "" || claims.TabID == "" {
		return Claims{}, fmt.Errorf("%w: missing required claims", ErrInvalidToken)
	}

	return claims, nil
}
