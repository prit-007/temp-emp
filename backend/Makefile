.DEFAULT_GOAL := intro

# ──────────────────────────────────────────────
# Development
# ──────────────────────────────────────────────
intro:
	@echo "Usage: make {target}"
	@echo ""
	@echo "Development:"
	@echo "  start-api          Start the API server"
	@echo "  start-api-dev      Start with hot-reload (nodemon)"
	@echo ""
	@echo "Testing:"
	@echo "  test               Run all tests"
	@echo "  test-wo-cache      Clear cache and run tests"
	@echo "  test-race          Run tests with race detector"
	@echo ""
	@echo "Migrations:"
	@echo "  migrate-up [N]     Run N pending migrations (default: all)"
	@echo "  migrate-down [N]   Revert N migrations (default: 1)"
	@echo "  migrate-status     Show migration status"
	@echo "  migrate-redo       Rollback and re-apply last migration"
	@echo ""
	@echo "Build:"
	@echo "  build              Build binary"
	@echo "  install            Build optimized binary"
	@echo ""
	@echo "Docker (dev):"
	@echo "  docker-up          Start dev services (postgres, redis, adminer)"
	@echo "  docker-down        Stop dev services"
	@echo "  docker-logs        Follow dev service logs"
	@echo ""
	@echo "Docker (production):"
	@echo "  prod-up            Start production stack"
	@echo "  prod-down          Stop production stack"
	@echo "  prod-logs          Follow production logs"
	@echo "  prod-build         Rebuild production images"

start-api:
	go run app.go api

start-api-dev:
	@nodemon --exec go run app.go api --signal SIGTERM

# ──────────────────────────────────────────────
# Testing
# ──────────────────────────────────────────────
test:
	go test -v ./...

clean-test-cache:
	go clean -testcache && go test ./...

test-wo-cache: clean-test-cache test

test-race:
	go test -race -v ./...

# ──────────────────────────────────────────────
# Migrations
# ──────────────────────────────────────────────
migrate-up:
	go run app.go migrate up

migrate-down:
	go run app.go migrate down

migrate-status:
	go run app.go migrate status

migrate-redo:
	go run app.go migrate redo

# ──────────────────────────────────────────────
# Build
# ──────────────────────────────────────────────
build:
	go build -o=employeepro .

install:
	go build -ldflags="-s -w" -o=employeepro .

# ──────────────────────────────────────────────
# Docker (development)
# ──────────────────────────────────────────────
docker-up:
	docker-compose up -d

docker-down:
	docker-compose down

docker-logs:
	docker-compose logs -f

# ──────────────────────────────────────────────
# Docker (production)
# ──────────────────────────────────────────────
prod-up:
	cp .env.production.example .env.production
	docker compose -f docker-compose.prod.yml up -d

prod-down:
	docker compose -f docker-compose.prod.yml down

prod-logs:
	docker compose -f docker-compose.prod.yml logs -f

prod-build:
	docker compose -f docker-compose.prod.yml build --no-cache

prod-migrate:
	docker compose -f docker-compose.prod.yml run --rm migrate
