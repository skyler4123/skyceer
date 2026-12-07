package token

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"strings"
	"testing"
	"time"
)

const secret = "test-secret"

func signJWT(t *testing.T, claims map[string]any, key string) string {
	t.Helper()
	header, _ := json.Marshal(map[string]string{"alg": "HS256", "typ": "JWT"})
	payload, _ := json.Marshal(claims)
	enc := func(b []byte) string { return base64.RawURLEncoding.EncodeToString(b) }
	unsigned := enc(header) + "." + enc(payload)
	mac := hmac.New(sha256.New, []byte(key))
	mac.Write([]byte(unsigned))
	return unsigned + "." + base64.RawURLEncoding.EncodeToString(mac.Sum(nil))
}

func validClaims() map[string]any {
	now := time.Now()
	return map[string]any{
		"sub":         "user-1",
		"company_id":  "company-1",
		"employee_id": "employee-1",
		"session_id":  "session-1",
		"tab_id":      "tab-1",
		"aud":         "ai-stream",
		"iat":         now.Unix(),
		"exp":         now.Add(90 * time.Second).Unix(),
		"jti":         "jti-1",
	}
}

func TestVerifyAcceptsValidToken(t *testing.T) {
	raw := signJWT(t, validClaims(), secret)

	claims, err := Verify(raw, secret, time.Now())
	if err != nil {
		t.Fatalf("expected valid token, got %v", err)
	}
	if claims.Sub != "user-1" || claims.SessionID != "session-1" || claims.TabID != "tab-1" {
		t.Fatalf("unexpected claims: %+v", claims)
	}
}

func TestVerifyRejectsExpiredToken(t *testing.T) {
	claims := validClaims()
	claims["exp"] = time.Now().Add(-time.Second).Unix()
	raw := signJWT(t, claims, secret)

	if _, err := Verify(raw, secret, time.Now()); err == nil {
		t.Fatal("expected expired token to fail")
	}
}

func TestVerifyRejectsWrongAudience(t *testing.T) {
	claims := validClaims()
	claims["aud"] = "other"
	raw := signJWT(t, claims, secret)

	if _, err := Verify(raw, secret, time.Now()); err == nil {
		t.Fatal("expected wrong audience to fail")
	}
}

func TestVerifyRejectsTamperedSignature(t *testing.T) {
	raw := signJWT(t, validClaims(), secret)
	parts := strings.Split(raw, ".")
	parts[2] = strings.Repeat("a", len(parts[2]))
	tampered := strings.Join(parts, ".")

	if _, err := Verify(tampered, secret, time.Now()); err == nil {
		t.Fatal("expected tampered token to fail")
	}
}

func TestVerifyRejectsTokenFromAnotherSecret(t *testing.T) {
	raw := signJWT(t, validClaims(), "other-secret")

	if _, err := Verify(raw, secret, time.Now()); err == nil {
		t.Fatal("expected token from another secret to fail")
	}
}

func TestVerifyRejectsMissingClaims(t *testing.T) {
	claims := validClaims()
	delete(claims, "session_id")
	raw := signJWT(t, claims, secret)

	if _, err := Verify(raw, secret, time.Now()); err == nil {
		t.Fatal("expected missing claim to fail")
	}
}

func TestVerifyRejectsMalformedToken(t *testing.T) {
	if _, err := Verify("not-a-jwt", secret, time.Now()); err == nil {
		t.Fatal("expected malformed token to fail")
	}
}
