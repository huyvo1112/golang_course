GO ?= go

.PHONY: help run test test-verbose test-race fmt vet tidy build check
COVERAGE_THRESHOLD ?= 60
COVERAGE_EXCLUDE ?= /mocks/|/docs/

help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "%-14s %s\\n", $$1, $$2}'

run: 
	$(GO) run ./cmd/main.go

test: ## Run all tests with verbose output
	$(GO) test -v ./...

test-coverage:
	go test ./... -coverpkg=./... -covermode=atomic -p 1 -coverprofile=coverage.tmp
	grep -vE "$(COVERAGE_EXCLUDE)" coverage.tmp > coverage.out
	go tool cover -html=coverage.out -o coverage.html
	@total=$$(go tool cover -func=coverage.out | grep total: | awk '{print $$3}' | sed 's/%//'); \
	if awk -v total="$$total" -v threshold="$(COVERAGE_THRESHOLD)" 'BEGIN { exit !(total < threshold) }'; then \
		echo "❌ Coverage ($$total%) is below threshold ($(COVERAGE_THRESHOLD)%)"; \
		exit 1; \
	else \
		echo "✅ Coverage ($$total%) meets threshold ($(COVERAGE_THRESHOLD)%)"; \
	fi
	go tool cover -func=coverage.out | tail -1

test-race: ## Run tests with the race detector (requires CGO and a C compiler)
	$(GO) test -race ./...

fmt: ## Format Go source files
	$(GO) fmt ./...

vet: ## Run Go static analysis
	$(GO) vet ./...

tidy: ## Clean up go.mod and go.sum
	$(GO) mod tidy

build: ## Build all packages
	$(GO) build ./...

check: fmt vet test build ## Run the main quality checks

swagger: ## Generate Swagger documentation
	swag init -g cmd/main.go -o docs