# ──────────────────────────────────────────────
# Build stage
# ──────────────────────────────────────────────
FROM docker.io/library/golang:1.25-alpine AS builder

RUN apk add --no-cache git ca-certificates tzdata

WORKDIR /app

# Cache dependencies layer
COPY go.mod go.sum ./
RUN go mod download

# Copy source and build
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build \
    -ldflags="-s -w" \
    -o /bin/employeepro .

# ──────────────────────────────────────────────
# Runtime stage
# ──────────────────────────────────────────────
FROM docker.io/library/alpine:3.21

RUN apk add --no-cache ca-certificates tzdata

RUN addgroup -S appgroup && adduser -S appuser -G appgroup

COPY --from=builder /bin/employeepro /usr/local/bin/employeepro
COPY --from=builder /app/database/migrations /app/database/migrations

USER appuser
WORKDIR /app

ENV PORT=8080
ENV TZ=UTC

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost:8080/health || exit 1

ENTRYPOINT ["employeepro"]
CMD ["api"]
