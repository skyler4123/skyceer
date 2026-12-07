# ai_streamer

Stateless Go SSE data plane for the Skyceer product chatbot.

- Rails owns the Gemini key, the File Search store, and the short-lived JWT.
- This service verifies the JWT, enforces CORS/body limits, fetches the setup
  from Rails' HMAC-protected internal endpoint, and proxies Gemini's streaming
  response as canonical `data: <json>` chunks.
- One active stream per user; a new stream cancels the previous one.

## Run

```bash
docker compose up -d ai-streamer
curl -s http://localhost:4100/healthz
```

`go run` does not auto-reload. After editing Go files:

```bash
docker compose restart ai-streamer
```

## Test

Go is not installed on the development host; run tests through the compose
service:

```bash
docker compose run --rm --no-deps ai-streamer go test ./...
```

## Environment

| Variable | Default | Purpose |
|---|---|---|
| `PORT` | `4100` | Listen port |
| `ALLOWED_ORIGINS` | localhost + distrobox origins | Browser CORS allow-list |
| `RAILS_INTERNAL_URL` | `http://host.docker.internal:3000` | Rails control plane |
| `STREAM_JWT_SECRET` | required | Must equal Rails `AI_STREAM_JWT_SECRET` |
| `INTERNAL_SERVICE_SECRET` | required | Must equal Rails `AI_STREAM_INTERNAL_SECRET` |
| `SETUP_CACHE_TTL` | `60s` | In-memory setup cache |
| `MAX_BODY_BYTES` | `65536` | Request body cap |
| `MAX_MESSAGES` | `24` | History cap |
| `MAX_MESSAGE_CHARS` | `4000` | Per-message cap |
| `MAX_TOTAL_CHARS` | `24000` | Whole-history cap |
| `HEARTBEAT_INTERVAL` | `15s` | SSE comment interval |
