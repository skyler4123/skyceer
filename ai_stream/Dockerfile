# syntax=docker/dockerfile:1
# check=error=true

# ai-stream image: the stateless Go SSE streamer for AI Assistant > Chat.
# One image for every environment — dev compose builds it from this file and
# bin/docker_push_ai_stream builds/pushes the same artifact for production.
# Nothing environment-specific is baked in: origin, Rails URL, corpus reload,
# and both shared secrets arrive as runtime env (see docs/AI_CHAT.md section 4).
# Build: docker build -f ai_stream/Dockerfile -t skyceer-ai-stream ai_stream

FROM docker.io/library/golang:1.22-alpine AS build

WORKDIR /src
COPY . .

# Vet + test gate the image: a red test fails the build in dev and on push.
RUN go vet ./... && go test ./... && CGO_ENABLED=0 go build -trimpath -o /out/ai-stream .

FROM docker.io/library/alpine:3.20 AS runtime

RUN apk add --no-cache ca-certificates && \
    addgroup -S appgroup && adduser -S -u 10000 -G appgroup appuser

WORKDIR /app
COPY --from=build /out/ai-stream /app/ai-stream
COPY --from=build /src/docs/chatbot /app/docs/chatbot

USER appuser

ENV PORT=4100 \
    CHATBOT_DOCS_DIR=/app/docs/chatbot

EXPOSE 4100

HEALTHCHECK --interval=10s --timeout=5s --retries=3 \
    CMD wget -qO- http://127.0.0.1:4100/healthz || exit 1

ENTRYPOINT ["/app/ai-stream"]
