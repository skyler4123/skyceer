package main

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"strings"
	"testing"
	"time"
)

func makeToken(t *testing.T, secret string, claims Claims) string {
	t.Helper()

	payload, err := json.Marshal(claims)
	if err != nil {
		t.Fatalf("marshal claims: %v", err)
	}

	encoded := base64.RawURLEncoding.EncodeToString(payload)
	mac := hmac.New(sha256.New, []byte(secret))
	mac.Write([]byte(encoded))

	return tokenVersion + "." + encoded + "." + hex.EncodeToString(mac.Sum(nil))
}

func validClaims(now time.Time) Claims {
	return Claims{
		Audience:   tokenAudience,
		EmployeeID: "employee-1",
		CompanyID:  "company-1",
		IssuedAt:   now.Unix(),
		ExpiresAt:  now.Add(90 * time.Second).Unix(),
		JTI:        "jti-1",
	}
}

func TestVerifyTokenAcceptsValidToken(t *testing.T) {
	now := time.Now()
	token := makeToken(t, "secret", validClaims(now))

	claims, err := verifyToken(token, "secret", now)
	if err != nil {
		t.Fatalf("expected valid token, got %v", err)
	}

	if claims.EmployeeID != "employee-1" || claims.CompanyID != "company-1" {
		t.Fatalf("unexpected claims: %+v", claims)
	}
}

func TestVerifyTokenParsesConversationAndLanguageClaims(t *testing.T) {
	now := time.Now()
	claims := validClaims(now)
	claims.ConversationID = "conversation-1"
	claims.Language = "vi"
	token := makeToken(t, "secret", claims)

	parsed, err := verifyToken(token, "secret", now)
	if err != nil {
		t.Fatalf("expected valid token, got %v", err)
	}
	if parsed.ConversationID != "conversation-1" || parsed.Language != "vi" {
		t.Fatalf("unexpected conv/lang claims: %+v", parsed)
	}
}

func TestVerifyTokenRejectsBadSignature(t *testing.T) {
	now := time.Now()
	token := makeToken(t, "other-secret", validClaims(now))

	if _, err := verifyToken(token, "secret", now); err == nil {
		t.Fatal("expected bad signature to be rejected")
	}
}

func TestVerifyTokenRejectsExpiredToken(t *testing.T) {
	now := time.Now()
	claims := validClaims(now)
	claims.ExpiresAt = now.Add(-time.Second).Unix()
	token := makeToken(t, "secret", claims)

	if _, err := verifyToken(token, "secret", now); err == nil {
		t.Fatal("expected expired token to be rejected")
	}
}

func TestVerifyTokenRejectsWrongAudience(t *testing.T) {
	now := time.Now()
	claims := validClaims(now)
	claims.Audience = "ai-stream"
	token := makeToken(t, "secret", claims)

	if _, err := verifyToken(token, "secret", now); err == nil {
		t.Fatal("expected wrong audience to be rejected")
	}
}

func TestVerifyTokenRejectsV1Tokens(t *testing.T) {
	now := time.Now()
	token := makeToken(t, "secret", validClaims(now))
	v1Token := "v1." + strings.TrimPrefix(token, tokenVersion+".")

	if _, err := verifyToken(v1Token, "secret", now); err == nil {
		t.Fatal("expected v1 token to be rejected")
	}
}

func TestVerifyTokenRejectsMalformedTokens(t *testing.T) {
	now := time.Now()

	for _, token := range []string{"", "v1", "v1.payload", "v2.a.b", "v1.."} {
		if _, err := verifyToken(token, "secret", now); err == nil {
			t.Fatalf("expected %q to be rejected", token)
		}
	}
}
