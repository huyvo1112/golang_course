GO ?= go

.PHONY: help run test test-verbose test-race fmt vet tidy build check

help: ## Show available commands
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "%-14s %s\\n", $$1, $$2}'

run: ## Run the health-check API
	$(GO) run ./cmd/main.go

test: ## Run all tests with verbose output
	$(GO) test -v ./...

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

DOCKER_IMAGE := golang_course:dev
DOCKER_CONTAINER := golang_course

# Build Docker image
docker-build:
	docker build -t $(DOCKER_IMAGE) .

# Run Go application
docker-run: docker-build
	-docker rm -f $(DOCKER_CONTAINER)
	docker run -d \
		--name $(DOCKER_CONTAINER) \
		-p 8080:8080 \
		-e REDIS_ADDR=host.docker.internal:6379 \
		$(DOCKER_IMAGE)

# Stop Go application
docker-stop:
	docker stop $(DOCKER_CONTAINER)
	docker rm $(DOCKER_CONTAINER)