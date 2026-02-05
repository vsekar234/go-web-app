# Stage 1: Build
# Using 1.22.5 explicitly to match your go.mod
FROM golang:1.22.5-alpine AS builder

WORKDIR /app

# Copy dependency files first for better caching
COPY go.mod ./
# If you have a go.sum, uncomment the next line:
# COPY go.sum ./

RUN go mod download

# Copy the rest of the source code
COPY . .

# CRITICAL: Build the static binary
# CGO_ENABLED=0 is mandatory for the 'static' distroless image
RUN CGO_ENABLED=0 GOOS=linux go build -o main .

# Stage 2: Final Runtime
FROM gcr.io/distroless/static-debian12

WORKDIR /app

# Copy the binary and static folder from the builder stage
COPY --from=builder /app/main .
COPY --from=builder /app/static ./static

# Optional: Run as non-root for security (recommended for Distroless)
USER 65532:65532

EXPOSE 8080

# Use the absolute path to the binary
CMD ["/app/main"]