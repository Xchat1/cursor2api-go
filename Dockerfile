# ---- Builder stage ----
FROM golang:1.26.12-alpine@sha256:4d2cf55d41880773be5cf6ad35fbdd53d3555d44e476a7892594482eac973bbe AS builder

COPY scripts/security-ca.sh /usr/local/bin/security-ca
RUN apk add --no-cache 'ca-certificates>=20261020-r0' openssl && sh /usr/local/bin/security-ca

WORKDIR /src

# Install build deps
RUN apk add --no-cache git ca-certificates

# Cache go modules layer
COPY go.mod go.sum ./
RUN go mod download

# Copy source and build
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w -extldflags '-static'" \
    -o /out/cursor2api-go .

# ---- Runtime stage ----
FROM node:22.24.0-alpine@sha256:83d923b3c7447fd998cbada9d918d67f64efc7375a104f4ce681f0e8cd496400

COPY scripts/security-ca.sh /usr/local/bin/security-ca
RUN apk add --no-cache 'ca-certificates>=20261020-r0' openssl && sh /usr/local/bin/security-ca

RUN apk --no-cache add ca-certificates

WORKDIR /app

# Copy binary and required assets
COPY --from=builder /out/cursor2api-go .
COPY static ./static
COPY jscode ./jscode

# Create non-root user
RUN adduser -D -g '' appuser && \
    chown -R appuser:appuser /app
USER appuser

EXPOSE 8002

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD wget --no-verbose --tries=1 --spider http://localhost:8002/health || exit 1

CMD ["./cursor2api-go"]
