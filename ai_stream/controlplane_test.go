package main

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestControlPlaneAuthorizePostsTokenWithoutBody(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			t.Errorf("method = %q", r.Method)
		}
		if r.URL.Path != "/internal/ai/chat_authorize" {
			t.Errorf("path = %q", r.URL.Path)
		}
		if r.Header.Get("X-Internal-Auth") != "internal" {
			t.Errorf("internal secret = %q", r.Header.Get("X-Internal-Auth"))
		}
		if r.Header.Get("Authorization") != "Bearer token-1" {
			t.Errorf("authorization = %q", r.Header.Get("Authorization"))
		}
		if r.ContentLength > 0 {
			t.Errorf("authorize should not send a body, got %d bytes", r.ContentLength)
		}

		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{"employee_id":"employee-1","company_id":"company-1"}`))
	}))
	defer server.Close()

	principal, err := NewControlPlane(server.URL, "internal", "stream-secret").Authorize(context.Background(), "token-1")
	if err != nil {
		t.Fatalf("Authorize: %v", err)
	}

	if principal.EmployeeID != "employee-1" || principal.CompanyID != "company-1" {
		t.Fatalf("principal = %+v", principal)
	}
}

func TestControlPlaneAuthorizePassesSuspensionThrough(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusForbidden)
		_, _ = w.Write([]byte(`{"errors":["Your company is suspended. Please top up to continue."]}`))
	}))
	defer server.Close()

	_, err := NewControlPlane(server.URL, "internal", "stream-secret").Authorize(context.Background(), "token-1")
	if err == nil || !strings.Contains(err.Error(), "suspended") {
		t.Fatalf("expected suspension error, got %v", err)
	}

	status, message := providerStatus(err)
	if status != http.StatusForbidden || !strings.Contains(message, "suspended") {
		t.Fatalf("status=%d message=%q", status, message)
	}
}

func TestControlPlaneRecordMessagePostsContentOnly(t *testing.T) {
	var capturedBody map[string]any
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			t.Errorf("method = %q", r.Method)
		}
		if r.URL.Path != "/internal/ai/chat_messages" {
			t.Errorf("path = %q", r.URL.Path)
		}
		if r.Header.Get("X-Internal-Auth") != "internal" {
			t.Errorf("internal secret = %q", r.Header.Get("X-Internal-Auth"))
		}
		if r.Header.Get("Authorization") != "Bearer token-1" {
			t.Errorf("authorization = %q", r.Header.Get("Authorization"))
		}
		if err := json.NewDecoder(r.Body).Decode(&capturedBody); err != nil {
			t.Errorf("decode body: %v", err)
		}
		w.WriteHeader(http.StatusAccepted)
		_, _ = w.Write([]byte(`{"message":"Question queued.","id":"job-1"}`))
	}))
	defer server.Close()

	err := NewControlPlane(server.URL, "internal", "stream-secret").RecordMessage(context.Background(), "token-1", "How do I add a branch?")
	if err != nil {
		t.Fatalf("RecordMessage: %v", err)
	}
	if len(capturedBody) != 1 || capturedBody["content"] != "How do I add a branch?" {
		t.Fatalf("body = %v, want only content", capturedBody)
	}
}

func TestControlPlaneRecordMessageTreats204AsSuccess(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	}))
	defer server.Close()

	if err := NewControlPlane(server.URL, "internal", "stream-secret").RecordMessage(context.Background(), "token-1", "Hi"); err != nil {
		t.Fatalf("RecordMessage 204: %v", err)
	}
}

func TestControlPlaneRecordMessageSurfacesFailure(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusInternalServerError)
		_, _ = w.Write([]byte(`{"errors":["boom"]}`))
	}))
	defer server.Close()

	if err := NewControlPlane(server.URL, "internal", "stream-secret").RecordMessage(context.Background(), "token-1", "Hi"); err == nil {
		t.Fatal("expected RecordMessage to fail on 500")
	}
}

func TestControlPlaneAuthorizeRejectsIncompletePrincipal(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		_, _ = w.Write([]byte(`{"employee_id":"employee-1"}`))
	}))
	defer server.Close()

	if _, err := NewControlPlane(server.URL, "internal", "stream-secret").Authorize(context.Background(), "token-1"); err == nil {
		t.Fatal("expected an incomplete principal to be rejected")
	}
}
