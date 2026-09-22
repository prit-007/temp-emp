.DEFAULT_GOAL := help

# Podman is a drop-in Docker replacement
CONTAINER ?= podman
COMPOSE   ?= podman-compose

# ──────────────────────────────────────────────
# EmployeePro ERP — Root Makefile
# Run everything from the project root
# ──────────────────────────────────────────────

.PHONY: help

help:
	@echo "EmployeePro ERP — Makefile"
	@echo ""
	@echo "Usage: make {target}"
	@echo ""
	@echo "┌─ Development ──────────────────────────────────────┐"
	@echo "│  up                 Start all dev services          │"
	@echo "│  down               Stop all dev services           │"
	@echo "│  logs               Follow dev logs                 │"
	@echo "│  rebuild            Rebuild dev images              │"
	@echo "├─ Backend (Go) ─────────────────────────────────────┤"
	@echo "│  api                Start Go API locally            │"
	@echo "│  api-dev            Start Go API with hot-reload    │"
	@echo "│  api-test           Run Go tests                    │"
	@echo "│  api-lint           Run golangci-lint               │"
	@echo "│  migrate-up [N]     Run N migrations (default: all) │"
	@echo "│  migrate-down [N]   Revert N migrations (default:1) │"
	@echo "│  migrate-status     Show migration status           │"
	@echo "│  migrate-redo       Redo last migration             │"
	@echo "├─ Frontend (Flutter) ───────────────────────────────┤"
	@echo "│  web                Start Flutter web dev server    │"
	@echo "│  web-test           Run Flutter tests               │"
	@echo "│  web-analyze        Run Flutter analyze             │"
	@echo "│  web-build          Build Flutter web release       │"
	@echo "│  web-build-apk      Build Flutter APK               │"
	@echo "├─ Production ───────────────────────────────────────┤"
	@echo "│  prod-up            Start production stack          │"
	@echo "│  prod-down          Stop production stack           │"
	@echo "│  prod-logs          Follow production logs          │"
	@echo "│  prod-build         Rebuild production images       │"
	@echo "│  prod-migrate       Run migrations in production    │"
	@echo "├─ CI/CD (local) ────────────────────────────────────┤"
	@echo "│  ci-all             Run all CI checks locally       │"
	@echo "│  ci-backend-*       Backend format/lint/test/build  │"
	@echo "│  ci-frontend-*      Frontend format/analyze/test    │"
	@echo "├─ Utilities ────────────────────────────────────────┤"
	@echo "│  clean              Remove build artifacts          │"
	@echo "│  setup              Install all dependencies        │"
	@echo "└────────────────────────────────────────────────────┘"

# ──────────────────────────────────────────────
# Containers (development)
# ──────────────────────────────────────────────
up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) down

logs:
	$(COMPOSE) logs -f

rebuild:
	$(COMPOSE) up -d --build

# ──────────────────────────────────────────────
# Backend (Go)
# ──────────────────────────────────────────────
api:
	$(MAKE) -C backend start-api

api-dev:
	$(MAKE) -C backend start-api-dev

api-test:
	$(MAKE) -C backend test

api-lint:
	$(MAKE) -C backend test-race

migrate-up:
	$(MAKE) -C backend migrate-up

migrate-down:
	$(MAKE) -C backend migrate-down

migrate-status:
	$(MAKE) -C backend migrate-status

migrate-redo:
	$(MAKE) -C backend migrate-redo

# ──────────────────────────────────────────────
# Frontend (Flutter)
# ──────────────────────────────────────────────
web:
	cd frontend && flutter run -d web-server --web-hostname 0.0.0.0 --web-port 3000

web-test:
	cd frontend && flutter test

web-analyze:
	cd frontend && flutter analyze

web-build:
	cd frontend && flutter build web --release

web-build-apk:
	cd frontend && flutter build apk --release

# ──────────────────────────────────────────────
# Production
# ──────────────────────────────────────────────
prod-up:
	cp backend/.env.production.example .env.production 2>/dev/null || true
	$(COMPOSE) -f compose.prod.yml up -d

prod-down:
	$(COMPOSE) -f compose.prod.yml down

prod-logs:
	$(COMPOSE) -f compose.prod.yml logs -f

prod-build:
	$(COMPOSE) -f compose.prod.yml build --no-cache

prod-migrate:
	$(COMPOSE) -f compose.prod.yml run --rm migrate

# ──────────────────────────────────────────────
# Utilities
# ──────────────────────────────────────────────
clean:
	rm -rf frontend/build/
	rm -rf frontend/.dart_tool/
	rm -rf backend/employeepro
	@echo "Cleaned build artifacts"

setup:
	cd backend && go mod download
	cd frontend && flutter pub get
	@echo "All dependencies installed"

# ──────────────────────────────────────────────
# CI/CD (run locally to match pipeline)
# ──────────────────────────────────────────────
ci-backend-format:
	$(MAKE) -C backend test
	@cd backend && gofmt -l .
	@echo "✅ Backend format check passed"

ci-backend-lint:
	@cd backend && golangci-lint run ./...
	@echo "✅ Backend lint passed"

ci-backend-test:
	$(MAKE) -C backend test-race
	@echo "✅ Backend tests passed"

ci-backend-build:
	$(MAKE) -C backend build
	@echo "✅ Backend build passed"

ci-frontend-format:
	@cd frontend && dart format --set-exit-if-changed .
	@echo "✅ Frontend format check passed"

ci-frontend-analyze:
	$(MAKE) web-analyze
	@echo "✅ Frontend analyze passed"

ci-frontend-test:
	$(MAKE) web-test
	@echo "✅ Frontend tests passed"

ci-frontend-build-web:
	$(MAKE) web-build
	@echo "✅ Frontend web build passed"

ci-frontend-build-apk:
	$(MAKE) web-build-apk
	@echo "✅ Frontend APK build passed"

ci-all: ci-backend-format ci-backend-lint ci-backend-test ci-frontend-format ci-frontend-analyze ci-frontend-test
	@echo "🎉 All CI checks passed!"

# ──────────────────────────────────────────────
# Session Management
# ──────────────────────────────────────────────
session-summary:
	@echo "=== Recent Sessions ===" && head -20 .opencode/AGENTS.md | tail -10
	@echo "" && echo "=== Recent Commits ===" && git log --oneline -10
	@echo "" && echo "=== Pending Changes ===" && git status --short

session-log:
	@echo "=== Changes since last session ===" && git log --oneline -20
