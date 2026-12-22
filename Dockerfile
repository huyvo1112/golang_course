
# Stage 1: Build Go application
FROM golang:1.27.3-alpine AS builder

WORKDIR /opt/app

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build \
    -o /out/golang_course ./cmd

# Stage 2: Runtime
FROM alpine:3.23.2 AS run

WORKDIR /app

RUN apk add --no-cache ca-certificates tzdata

COPY --from=builder /out/golang_course .

CMD ["/app/golang_course"]
