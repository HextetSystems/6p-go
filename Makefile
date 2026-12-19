GO ?= go
BINARY ?= 6p
# renovate: datasource=go depName=golang.org/x/vuln
GOVULNCHECK_VERSION ?= v1.11.0
VERSION ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)
REVISION ?= $(shell git rev-parse --short=7 HEAD 2>/dev/null || echo unknown)
CREATED ?= $(shell date -u +%Y-%m-%dT%H:%M:%SZ)
VERSION_PKG := github.com/HextetSystems/6p-go/internal/version
LDFLAGS := -X $(VERSION_PKG).Version=$(VERSION) -X $(VERSION_PKG).Commit=$(REVISION) -X $(VERSION_PKG).Date=$(CREATED)

.DEFAULT_GOAL := help

.PHONY: help build install test race test-race vet fmt check verify govulncheck release-check github-release-check snapshot deps clean

help: ## Show available tasks
	@awk 'BEGIN {FS = ":.*## "; printf "Usage: make <task>\n\nTasks:\n"} /^[a-zA-Z0-9_-]+:.*## / {printf "  %-20s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

build: ## Build the client binary with version metadata
	$(GO) build -trimpath -ldflags "$(LDFLAGS)" -o $(BINARY) ./cmd/6p

install: ## Install the client
	$(GO) install -ldflags "$(LDFLAGS)" ./cmd/6p

test: ## Run all tests
	$(GO) test ./...

race: test-race ## Run all tests with the race detector

test-race: ## Run all tests with the race detector
	$(GO) test -race ./...

vet: ## Run Go static analysis
	$(GO) vet ./...

fmt: ## Format Go source files
	$(GO) fmt ./...

check: race vet ## Run race tests and vet

verify: ## Check formatting and module tidiness
	@test -z "$(shell gofmt -l $$(find . -type f -name '*.go' -not -path './vendor/*'))"
	$(GO) mod tidy -diff

govulncheck: ## Check known vulnerabilities with pinned govulncheck
	$(GO) run golang.org/x/vuln/cmd/govulncheck@$(GOVULNCHECK_VERSION) ./...

release-check: ## Validate GoReleaser configuration
	goreleaser check

github-release-check: ## Test safe GitHub release publication with stubbed APIs
	scripts/test-github-release.sh

snapshot: ## Build local release archives without publishing
	goreleaser release --snapshot --clean --skip=publish

deps: ## Download Go module dependencies
	$(GO) mod download

clean: ## Remove generated build and test artifacts
	$(GO) clean -testcache
	rm -f -- $(BINARY) coverage.out
