# AGENTS.md — EmployeePro Monorepo Context

> **Purpose**: Unified knowledge base for all AI agents working on the EmployeePro project.
> Backend follows the **Improwised/golang-api** boilerplate exactly. Only relevant parts kept.

---

## 🔄 Session Management Rules

### START of EVERY session:
1. Read the `## 📜 Session Changelog` section below to understand recent changes
2. Read `git log --oneline -20` to see recent commits
3. Check for any pending changes with `git status`

### END of EVERY session:
1. Summarize what was accomplished in this session
2. Update the `## 📜 Session Changelog` section with:
   - Date (YYYY-MM-DD)
   - Brief summary of changes (1-3 bullet points)
   - Any known issues or follow-ups
3. Run `git status` and prompt user to commit if there are changes

---

## 🎯 Executive Summary

EmployeePro is a cross-platform Employee Management System (EMS) transitioning from a Flutter prototype to a production-grade, open-source ERP.

- **Backend**: Go Fiber (Improwised/golang-api template)
- **Frontend**: Flutter (feature-first, Riverpod)
- **Database**: PostgreSQL (goqu query builder)
- **Real-time**: Watermill (Redis Pub/Sub) + Fiber WebSockets
- **Architecture**: Multi-company, multi-tenant, open-source ERP
- **Containers**: Podman (not Docker) — fully compatible, drop-in replacement

**Current State:** Backend is production-ready with 80+ passing TDD tests. Flutter frontend has complete role-based dashboards, company management, calendar, reports, overtime tracking, org chart, and onboarding wizard. **Phase 1 (Real-time Location Tracking) is complete** with geofencing, WebSocket streaming, and background GPS. **Phase 2 (UI/UX Redesign) is complete** with Material 3 design system, skeleton loaders, and comprehensive component library. **Infrastructure is production-ready** with Podman compose, migration runner, nginx reverse proxy, and pre-commit hooks.

---

## 🏢 Multi-Company Architecture

EmployeePro is designed as a **self-hosted, open-source, multi-company ERP**. Any user can create unlimited companies. All data is strictly isolated per company.

### Key Principles

1. **Company Isolation**: Every business entity (employees, tasks, attendance, leave, payroll, location) is scoped to a company via `company_id` foreign key
2. **JWT Company Context**: JWT tokens carry `company_id` and `role` claims. All protected endpoints validate company membership
3. **Graceful Shutdown**: All resources (HTTP server, DB connections, Redis, Watermill) shut down cleanly on SIGINT/SIGTERM
4. **Comprehensive Error Handling**: Typed error codes (`pkg/errors/`), panic recovery middleware, structured JSend responses

### Company Flow

1. User registers/logs in → receives JWT (no company context yet)
2. User creates or selects a company → JWT refreshed with `company_id` + `role`
3. All subsequent API calls include company context from JWT
4. Users can switch companies at any time via the company switcher in the app bar

### JWT Token Structure

```json
{
  "iss": "employeepro",
  "sub": "<user_id>",
  "company_id": "<company_id or empty>",
  "role": "<owner|admin|manager|employee>",
  "iat": <timestamp>,
  "exp": <timestamp>
}
```

### Auth Flow

1. **Login**: POST `/login` with optional `company_id` → returns JWT with company context if provided
2. **Select Company**: POST `/select-company` → refreshes JWT with new company_id + role
3. **All protected endpoints**: Extract `company_id` from JWT locals, validate membership
4. **Company-required endpoints**: `mw.RequireCompany` middleware ensures company context exists

### RBAC Matrix

| Role                     | Permissions                                                        |
| ------------------------ | ------------------------------------------------------------------ |
| **Owner**                | Full company control, bulk import, payroll, member management      |
| **Admin**                | All employees, payroll, assign leads, global map view, bulk import |
| **Manager/Project Lead** | Team tasks, approve team leaves, team map view                     |
| **Employee**             | Punch in/out, own tasks, apply leave, own location                 |

| Feature | Employee | Manager | Admin | Owner |
|---------|----------|---------|-------|-------|
| Punch In/Out | ✅ | ✅ | ✅ | ✅ |
| My Tasks | ✅ | ✅ | ✅ | ✅ |
| Apply Leave | ✅ | ✅ | ✅ | ✅ |
| Approve Leaves | ❌ | ✅ | ✅ | ✅ |
| Team Tasks | ❌ | ✅ | ✅ | ✅ |
| Bulk Import | ❌ | ❌ | ✅ | ✅ |
| Payroll | ❌ | ❌ | ✅ | ✅ |
| Company Settings | ❌ | ❌ | ✅ | ✅ |
| Shift Management | ❌ | ❌ | ✅ | ✅ |
| Branch Management | ❌ | ❌ | ✅ | ✅ |
| Org Chart | ❌ | ❌ | ✅ | ✅ |
| Reports | ❌ | ❌ | ✅ | ✅ |

RBAC enforced via `middlewares.Authenticated` + `middlewares.RequireRole()` on protected routes + role claim in JWT.

### Graceful Shutdown Strategy

All resources shut down in order on SIGINT/SIGTERM:

1. HTTP server (Fiber `ShutdownWithContext` with 15s timeout)
2. Redis client (`Shutdown(ctx)`)
3. Database connection (`sqlDB.Close()`)
4. Watermill publisher (`Close()`)
5. Logger flush and exit

### Error Handling Package (`pkg/errors/`)

- **Typed error codes**: `ErrInternal`, `ErrValidation`, `ErrNotFound`, `ErrUnauthorized`, `ErrForbidden`, `ErrConflict`, `ErrCompanyNotFound`, `ErrNotCompanyMember`, etc.
- **AppError struct**: Code, Message, Details, StatusCode, underlying error
- **Helper functions**: `Internal()`, `NotFound()`, `Validation()`, `Unauthorized()`, `Forbidden()`, `Conflict()`, `CompanyNotFound()`, `NotCompanyMember()`
- **Error handler middleware**: Catches `AppError` and returns proper JSend format
- **Panic recovery middleware**: Catches panics, logs with Zap, returns 500

---

## 🏗️ Monorepo Structure

```
employeepro-monorepo/
├── Makefile                          # Root Makefile (Podman + Flutter + Go)
├── compose.yaml                      # Dev: postgres, redis, api, web, adminer
├── compose.prod.yml                  # Prod: + nginx reverse proxy, migration runner
├── .gitignore
├── nginx/
│   └── nginx.conf                    # Routes /api/* → Go, / → Flutter web
├── backend/                          # Go Fiber API (Improwised template)
│   ├── app.go                        # Entry point → cli.Init()
│   ├── go.mod                        # module github.com/employeepro/backend
│   ├── go.sum
│   ├── Makefile                      # Backend-specific targets
│   ├── Dockerfile                    # Production multi-stage build
│   ├── Dockerfile.dev                # Dev with air hot-reload
│   ├── Dockerfile.migrate            # Migration runner container
│   ├── .air.toml                     # Air hot-reload config
│   ├── .env.example
│   ├── .env.production.example
│   ├── .golangci.yaml                # v2 config with linters
│   ├── .mockery.yaml                 # go generate mock generation
│   ├── cli/                          # Cobra command definitions
│   │   ├── main.go                   # rootCmd: api, migrate, worker, dead-letter-queue
│   │   ├── api.go                    # fiber.New() → database.Connect() → routes.Setup()
│   │   ├── migration.go              # migrate up/down/status/redo with step control
│   │   ├── worker.go                 # watermill subscriber runner
│   │   ├── dead_letter_queue.go      # failed job reprocessor
│   │   └── workers/                  # Worker structs (Handle method)
│   │       ├── worker_handler.go     # RegisterWorkerStruct() registry
│   │       └── *.go                  # Individual workers
│   ├── config/                       # envconfig struct binding
│   │   ├── main.go                   # AppConfig, GetConfig(), LoadTestEnv()
│   │   ├── db.go                     # DBConfig (Dialect, Host, Port, etc.)
│   │   └── mq.go                     # MQConfig (Dialect, Redis/RabbitMQ/Kafka)
│   ├── constants/                    # Shared string/error constants
│   │   └── constant.go
│   ├── controllers/
│   │   └── api/
│   │       └── v1/                   # Versioned controllers
│   │           ├── auth_controller.go
│   │           ├── websocket_controller.go
│   │           ├── *_controller.go
│   │           └── *_controller_test.go
│   ├── database/
│   │   ├── main.go                   # Connect() → *goqu.Database
│   │   └── migrations/               # sql-migrate files (6 migrations + seed data)
│   │       ├── 000001_create_initial_schema.up.sql
│   │       ├── 000002_create_multi_company_schema.up.sql
│   │       ├── 000003_create_password_resets.up.sql
│   │       ├── 000004_create_location_calendar_reports.up.sql
│   │       ├── 000005_create_industry_agnostic_schema.up.sql
│   │       └── 000006_seed_mock_data.up.sql
│   ├── middlewares/
│   │   ├── middleware.go
│   │   ├── authenticated.go
│   │   ├── rbac.go
│   │   ├── error_handler.go
│   │   └── http_logger.go
│   ├── models/                       # One file per table, goqu queries
│   ├── services/                     # Business logic layer
│   ├── routes/
│   │   └── main.go                   # Setup(app, goqu, logger, cfg) → register all routes
│   ├── pkg/                          # Reusable packages
│   │   ├── jwt/jwt.go
│   │   ├── errors/errors.go
│   │   ├── watermill/
│   │   │   ├── publisher.go
│   │   │   └── subscriber.go
│   │   ├── events/events.go
│   │   └── structs/
│   │       ├── requests.go
│   │       └── response.go
│   ├── utils/
│   │   ├── json_response.go
│   │   ├── password_hash.go
│   │   └── validator.go
│   ├── logger/main.go
│   ├── testutil/                     # SQLite test DB + fixtures
│   └── helpers/
│
├── frontend/                         # Flutter Application
│   ├── lib/
│   │   ├── core/                     # API clients, themes, RBAC enums
│   │   │   ├── api/
│   │   │   ├── theme/
│   │   │   │   └── app_theme.dart    # Material 3 design system
│   │   │   ├── widgets/              # Reusable UI components
│   │   │   │   ├── custom_button.dart
│   │   │   │   ├── custom_card.dart
│   │   │   │   ├── custom_text_field.dart
│   │   │   │   ├── stat_card.dart
│   │   │   │   ├── status_badge.dart
│   │   │   │   ├── avatar_widget.dart
│   │   │   │   ├── empty_state.dart
│   │   │   │   ├── error_boundary.dart
│   │   │   │   └── skeleton_loader.dart  # Skeleton loading widgets
│   │   │   ├── errors/
│   │   │   │   └── app_error.dart
│   │   │   ├── services/
│   │   │   │   └── error_handler.dart
│   │   │   └── core.dart              # Barrel export
│   │   ├── features/                 # Feature-first (Riverpod)
│   │   │   ├── admin/
│   │   │   ├── auth/
│   │   │   ├── attendance/
│   │   │   ├── calendar/
│   │   │   ├── company/
│   │   │   ├── dashboard/
│   │   │   ├── employee_import/
│   │   │   ├── leave/
│   │   │   ├── location/
│   │   │   ├── manager/
│   │   │   ├── onboarding/
│   │   │   ├── org_chart/
│   │   │   ├── overtime/
│   │   │   ├── payroll/
│   │   │   ├── reports/
│   │   │   ├── settings/
│   │   │   └── tasks/
│   │   ├── screens/                  # LEGACY — not routed, to be removed
│   │   └── main.dart
│   ├── Dockerfile                    # Production Flutter web build + nginx
│   ├── Dockerfile.dev                # Dev server with hot-reload
│   └── nginx.conf                    # SPA fallback, caching
│
└── README.md
```

---

## 🔑 Boilerplate Architecture Flow (Critical)

```
app.go (main)
  └→ cli.Init(cfg, logger)          # Cobra root command
       └→ cli/api.go                 # "api" subcommand
            ├→ database.Connect(cfg.DB)        # Returns *goqu.Database
            ├→ events.NewEventBus(logger)      # In-process event bus
            ├→ watermill.InitPublisher(cfg)    # Message queue publisher
            └→ routes.Setup(app, db, logger, cfg, events, pub)
                 ├→ middlewares.NewMiddleware(cfg, logger)
                 └→ setupXxxController(v1, goqu, logger, middlewares, ...)
                      ├→ models.InitXxxModel(goqu)       # Model gets db
                      ├→ services.NewXxxService(&model)   # Service gets model
                      └→ controller.NewXxxController(...) # Controller gets service
                           └→ v1.Post("/path", controller.Method)
```

**Every new resource follows this exact chain. No exceptions.**

---

## 📐 Improwised Boilerplate Patterns (MUST Follow)

### Model Pattern (`models/`)

```go
const XxxTable = "xxx"

type Xxx struct {
    ID        string `json:"id"`
    FieldName string `json:"field_name" db:"field_name" validate:"required"`
}

type XxxModel struct {
    db *goqu.Database
}

func InitXxxModel(goqu *goqu.Database) (XxxModel, error) {
    return XxxModel{db: goqu}, nil
}

func (model *XxxModel) GetById(id string) (Xxx, error) {
    // model.db.From(XxxTable).Where(...).ScanStruct(...)
}
```

### Service Pattern (`services/`)

```go
type XxxService struct {
    xxxModel *models.XxxModel
}

func NewXxxService(xxxModel *models.XxxModel) *XxxService {
    return &XxxService{xxxModel: xxxModel}
}

func (svc *XxxService) DoSomething(...) (models.Xxx, error) {
    // Business logic + calls to model
}
```

### Controller Pattern (`controllers/api/v1/`)

```go
type XxxController struct {
    xxxService *services.XxxService
    logger     *zap.Logger
}

func NewXxxController(goqu *goqu.Database, logger *zap.Logger) (*XxxController, error) {
    model, err := models.InitXxxModel(goqu)
    if err != nil { return nil, err }
    svc := services.NewXxxService(&model)
    return &XxxController{xxxService: svc, logger: logger}, nil
}

func (ctrl *XxxController) GetXxx(c *fiber.Ctx) error {
    // Parse params → call service → return utils.JSONSuccess/JSONFail/JSONError
}
```

### Route Registration (`routes/main.go`)

```go
func setupXxxController(v1 fiber.Router, goqu *goqu.Database, logger *zap.Logger, ...) error {
    ctrl, err := controller.NewXxxController(goqu, logger)
    if err != nil { return err }

    router := v1.Group("/xxx")
    router.Get(fmt.Sprintf("/:%s", constants.ParamXxxId), ctrl.GetXxx)
    router.Post("/", ctrl.CreateXxx)
    return nil
}
```

### JSON Response Pattern (`utils/json_response.go`)

All responses use **JSend format** via `clevergo.tech/jsend`:

```go
utils.JSONSuccess(c, http.StatusOK, data)
utils.JSONFail(c, http.StatusBadRequest, "message")
utils.JSONError(c, http.StatusInternalServerError, "error message")
```

### Worker Pattern (`cli/workers/`)

```go
type XxxWorker struct {
    FieldA string
    FieldB string
}

func (w XxxWorker) Handle() error {
    return nil
}

// Register in worker_handler.go:
func RegisterWorkerStruct() []interface{} {
    return []interface{}{XxxWorker{}}
}
```

---

## 🛠️ Tech Stack

### Backend (Go - Improwised Boilerplate)

| Purpose        | Package                                          | Notes                                    |
| -------------- | ------------------------------------------------ | ---------------------------------------- |
| HTTP Framework | `github.com/gofiber/fiber/v2`                    | Core web server                          |
| WebSocket      | `github.com/gofiber/contrib/websocket`           | Real-time location                       |
| DB Driver      | `github.com/lib/pq`                              | PostgreSQL                               |
| Query Builder  | `github.com/doug-martin/goqu/v9`                 | SQL abstraction                          |
| JWT            | `github.com/lestrrat-go/jwx/v2`                  | Token create/parse (boilerplate pkg/jwt) |
| CLI            | `github.com/spf13/cobra`                         | Command system                           |
| Config         | `github.com/kelseyhightower/envconfig`           | Env → struct                             |
| Env Loader     | `github.com/joho/godotenv`                       | .env file loading                        |
| Logger         | `go.uber.org/zap`                                | Structured logging                       |
| Response       | `clevergo.tech/jsend`                            | JSend JSON format                        |
| Validation     | `gopkg.in/go-playground/validator.v9`            | Input validation                         |
| MQ             | `github.com/ThreeDotsLabs/watermill`             | Message queue abstraction                |
| MQ Redis       | `github.com/ThreeDotsLabs/watermill-redisstream` | Redis MQ backend                         |
| Events         | `github.com/asaskevich/EventBus`                 | In-process pub/sub                       |
| Migration      | `github.com/rubenv/sql-migrate`                  | DB schema versioning                     |
| ID Generation  | `github.com/rs/xid`                              | Unique IDs                               |
| Password       | `golang.org/x/crypto`                            | bcrypt hashing                           |
| Testing        | `github.com/stretchr/testify`                    | Test assertions                          |
| Mocking        | `github.com/vektra/mockery`                      | Interface mock generation                |
| Linting        | `golangci-lint` (v2)                             | Pre-commit with 15+ linters              |

### Frontend (Flutter)

| Purpose          | Package                                                           | Notes                                  |
| ---------------- | ----------------------------------------------------------------- | -------------------------------------- |
| State Management | `flutter_riverpod`, `riverpod_annotation`                         | Provider-based DI                      |
| HTTP Client      | `dio`                                                             | Interceptors for auth                  |
| WebSocket        | `web_socket_channel`                                              | Real-time location                     |
| Map              | `flutter_map` (v6+), `latlong2`                                   | OpenStreetMap                          |
| Geolocation      | `geolocator`                                                      | GPS tracking                           |
| Kanban           | `appflowy_board`                                                  | Drag-drop task board                   |
| Charts           | `fl_chart`                                                        | Dashboard analytics                    |
| Secure Storage   | `flutter_secure_storage`                                          | Token storage                          |
| File Picker      | `file_picker`                                                     | Document upload                        |
| Bottom Nav       | `awesome_bottom_bar`                                              | Navigation                             |
| Calendar         | `table_calendar`                                                  | Leave/attendance calendar              |
| Date Picker      | `date_picker_timeline`                                            | Horizontal date strip                  |
| Skeleton Loaders | `skeletonizer` (v2.1+)                                            | Auto skeleton from widgets             |
| Animations       | `flutter_animate`                                                 | Declarative animations                 |
| Utils            | `intl`, `uuid`, `logger`, `freezed_annotation`, `json_annotation` | Formatting, IDs, logging, immutability |

### Infrastructure

| Service    | Purpose                                 |
| ---------- | --------------------------------------- |
| PostgreSQL | Primary database                        |
| Redis      | MQ broker + WebSocket Pub/Sub + caching |
| Podman     | Container runtime (Docker-compatible)   |
| nginx      | Reverse proxy (prod)                    |

---

## 🚫 Boilerplate Features NOT Used

| Feature               | Why Removed                                   |
| --------------------- | --------------------------------------------- |
| Ory Kratos            | Using built-in JWT auth (`pkg/jwt`) instead   |
| Flipt (feature flags) | Not needed for initial scope                  |
| Sentry monitoring     | Can add later if needed                       |
| Prometheus metrics    | Can add later if needed                       |
| SMTP helper           | Will add dedicated notification service later |
| MySQL/SQLite dialects | PostgreSQL only (`DB_DIALECT=postgres`)       |
| Google Cloud Pub/Sub  | Redis-only MQ backend                         |
| Kafka/RabbitMQ        | Redis-only MQ backend                         |

**Do NOT suggest or reintroduce these unless explicitly asked.**

---

## 📋 Environment Variables

### Development (`.env.example`)

```env
IS_DEVELOPMENT=true
DEBUG=true
APP_PORT=127.0.0.1:8080
APP_ENV=local

# PostgreSQL
DB_DIALECT=postgres
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=employeepro
DB_PASSWORD=dev-password
DB_NAME=employeepro_db
DB_QUERYSTRING=sslmode=disable

# JWT
JWT_SECRET=dev-secret-change-me

# Migration
MIGRATION_DIR=database/migrations

# Message Queue (Redis)
MQ_DIALECT=redis
REDIS_HOST=localhost:6379
CONSUMER_GROUP=employeepro
MQ_TRACK=true
MQ_DEBUG=false
DEAD_LETTER_QUEUE=employeepro_dead_queue

# Multi-Company
DEFAULT_COMPANY_ID=
ALLOW_AUTO_CREATE_COMPANY=true
```

### Production (`.env.production.example`)

```env
IS_DEVELOPMENT=false
DEBUG=false
APP_PORT=0.0.0.0:8080
APP_ENV=production
DB_PASSWORD=<strong-password>
JWT_SECRET=<openssl-rand-base64-64>
REDIS_PASSWORD=<strong-password>
HTTP_PORT=80
HTTPS_PORT=443
```

---

## 🗄️ Database Schema

### Core Tables
- `employees` — Users with company_id, branch_id, shift_id, employee_code, dob, gender, emergency_contact, employment_type, hourly_rate
- `companies` — Multi-tenant companies with slug, owner_id, status, settings (JSONB)
- `company_members` — Employee-company membership with role, status, joined_at

### Business Tables (all company-scoped)
- `attendance_events`, `attendance_summaries`
- `leave_types`, `leave_requests`, `leave_balances`
- `tasks` (with project_id)
- `payroll_ledger`, `payroll_rules`, `payroll_summaries`
- `location_tracking`, `location_history`
- `calendar_events`, `reminders`
- `projects`, `project_members`
- `reports`

### Settings Tables
- `company_settings` — Industry, size, timezone, currency, fiscal year, attendance policy, payroll config, features
- `shifts` — Configurable shifts per company
- `employee_shifts` — Employee-shift assignments
- `overtime_records` — Overtime tracking with approval
- `branches` — Multi-location support with geofencing
- `org_units` — Hierarchical departments/divisions/teams
- `attendance_policies` — Customizable attendance rules

### Utility Tables
- `password_resets` — Token-based password recovery
- `departments` — Department definitions
- `chat_messages`, `events` (audit log), `salary_transfers`, `agent_suggestions`

### Model Conventions

- Timestamps: `string` for DB-generated fields (CreatedAt, UpdatedAt)
- Nullable fields: `*string`, `*float64`, `*time.Time` for columns that can be NULL
- User fields: `Phone *string`, `DepartmentID *string`, `ManagerID *string`
- Task fields: `Description *string`, `Category *string`, `Deadline *string`, `EstimatedHours *float64`, `SpentHours *float64`

### SQLite Compatibility

All models use `string` for DB-generated timestamps (not `time.Time`) and pointers for nullable fields. This ensures compatibility with both SQLite (tests) and PostgreSQL (production).

---

## 🌐 API Endpoints

### Auth
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/login` | Authenticate user, receive JWT |
| POST | `/register` | Register new user |
| POST | `/select-company` | Select company context |

### Company
| Method | Endpoint | RBAC |
|--------|----------|------|
| POST | `/companies` | Authenticated |
| GET | `/companies/my` | Authenticated |
| GET | `/companies/:id` | Authenticated |
| GET | `/companies/:id/members` | Authenticated |
| POST | `/companies/:id/members` | Admin/Owner |
| DELETE | `/companies/:id/members/:empId` | Admin/Owner |

### Employee Import
| Method | Endpoint | RBAC |
|--------|----------|------|
| GET | `/employees/import/template` | Admin/Owner |
| POST | `/employees/import/preview` | Admin/Owner |
| POST | `/employees/import/execute` | Admin/Owner |

### Attendance
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/attendance/punch-in` | Clock in (idempotent) |
| POST | `/attendance/punch-out` | Clock out |
| GET | `/attendance/summary` | Daily summary |

### Leave
| Method | Endpoint | RBAC |
|--------|----------|------|
| GET/POST | `/leaves/types` | Admin for write |
| POST | `/leaves/request` | All |
| GET | `/leaves/my-requests` | All |
| GET | `/leaves/balances` | All |
| POST | `/leaves/cancel` | All |
| GET | `/leaves/pending` | Manager+ |
| POST | `/leaves/approve` | Manager+ |
| POST | `/leaves/reject` | Manager+ |

### Tasks
| Method | Endpoint | RBAC |
|--------|----------|------|
| GET/POST | `/tasks` | All |
| GET | `/tasks/my` | All |
| GET | `/tasks/team` | Manager+ |
| GET/PATCH/DELETE | `/tasks/:id` | All |
| POST | `/tasks/:id/time` | All |

### Payroll
| Method | Endpoint | RBAC |
|--------|----------|------|
| GET/POST | `/payroll/ledger` | Admin for write |
| POST | `/payroll/approve` | Admin/Owner |
| POST | `/payroll/reverse` | Admin/Owner |

### Location
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/location/ping` | Record GPS ping (geofence validation) |
| GET | `/location/my` | Own location history |
| POST | `/location/active` | Active employee locations |
| GET | `/location/history/:id` | Location history |
| WS | `/location/ws` | Real-time WebSocket streaming |

### Calendar
| Method | Endpoint | RBAC |
|--------|----------|------|
| GET/POST/PATCH/DELETE | `/calendar/events` | Admin for write |
| GET/POST | `/reminders` | Admin for write |

### Reports
| Method | Endpoint | RBAC |
|--------|----------|------|
| GET | `/reports/summary` | Admin |
| GET | `/reports/attendance` | Admin |
| GET | `/reports/leave` | Admin |
| GET | `/reports/payroll` | Admin |

### Projects
| Method | Endpoint | RBAC |
|--------|----------|------|
| GET/POST/PATCH/DELETE | `/projects` | Admin for write |
| GET/POST | `/projects/:id/members` | Admin for write |

### Settings
| Method | Endpoint | RBAC |
|--------|----------|------|
| GET/PATCH | `/settings` | Admin |
| GET/POST/PATCH/DELETE | `/shifts` | Admin |
| GET/POST/PATCH/DELETE | `/branches` | Admin |
| GET | `/org/tree` | All |
| GET/PATCH | `/overtime` | Admin for write |

### Password
| Method | Endpoint | Auth |
|--------|----------|------|
| POST | `/password/reset/request` | Public |
| POST | `/password/reset/confirm` | Public |

### Health
| Method | Endpoint | Auth |
|--------|----------|------|
| GET | `/healthz` | Public |

### Error Codes

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `INTERNAL_ERROR` | 500 | Internal server error |
| `VALIDATION_ERROR` | 400 | Request validation failed |
| `NOT_FOUND` | 404 | Resource not found |
| `UNAUTHORIZED` | 401 | Authentication required or invalid |
| `FORBIDDEN` | 403 | Insufficient permissions |
| `CONFLICT` | 409 | Resource conflict (duplicate) |
| `BAD_REQUEST` | 400 | Malformed request |
| `COMPANY_NOT_FOUND` | 404 | Company does not exist |
| `COMPANY_INACTIVE` | 403 | Company is suspended/inactive |
| `NOT_COMPANY_MEMBER` | 403 | User is not a member of the company |
| `COMPANY_SLUG_EXISTS` | 409 | Company slug already taken |
| `ALREADY_COMPANY_MEMBER` | 409 | User is already a member |
| `USER_NOT_FOUND` | 404 | User does not exist |
| `INVALID_CREDENTIALS` | 401 | Wrong email or password |
| `DUPLICATE_EMAIL` | 409 | Email already registered |

---

## 🏭 Industry-Agnostic Architecture

EmployeePro is designed for **every industry** — from 15-person startups to 1500+ enterprises. Not IT-focused.

### Supported Industries (with auto-configured defaults)

| Industry      | Shifts                  | Work Days | Hours/Day | Key Departments                          |
| ------------- | ----------------------- | --------- | --------- | ---------------------------------------- |
| IT            | General (9-6)           | 5         | 8         | Engineering, Product, Design, QA, DevOps |
| Manufacturing | Morning/Evening/Night   | 6         | 8         | Production, QC, Maintenance, Warehouse   |
| Healthcare    | Day/Night (12h)         | 5         | 12        | Medical, Nursing, Pharmacy, Lab          |
| Retail        | Opening/Closing         | 6         | 8         | Sales, Inventory, Customer Service       |
| Construction  | Day Shift (7-5)         | 6         | 10        | Site, Engineering, Safety, Procurement   |
| Education     | School Hours            | 5         | 8         | Academic, Admin, Library, Sports         |
| Hospitality   | Morning/Afternoon/Night | 6         | 8         | Front Desk, Housekeeping, F&B, Kitchen   |
| Logistics     | Day/Night (12h)         | 6         | 12        | Operations, Fleet, Warehouse, Dispatch   |

### Industry Defaults System

- `services.GetIndustryDefaults(industry)` returns shifts, departments, attendance policies
- Auto-configured on company creation or via onboarding wizard
- Fully customizable after setup

---

## 📋 Complete Feature Matrix

| Feature                          | Backend | Flutter | Tests | Status              |
| -------------------------------- | ------- | ------- | ----- | ------------------- |
| Multi-company                    | ✅      | ✅      | ✅    | Complete            |
| Company switcher                 | ✅      | ✅      | ✅    | Complete            |
| Bulk employee import             | ✅      | ✅      | ✅    | Complete            |
| Password reset                   | ✅      | —       | ✅    | Backend done        |
| Shift management                 | ✅      | ✅      | ✅    | Complete            |
| Overtime tracking                | ✅      | ✅      | ✅    | Complete            |
| Branch management                | ✅      | ✅      | ✅    | Complete            |
| Org chart                        | ✅      | ✅      | ✅    | Complete            |
| Calendar events                  | ✅      | ✅      | —     | Complete            |
| Reminders                        | ✅      | —       | —     | Backend done        |
| Project tracking                 | ✅      | —       | —     | Backend done        |
| Reports                          | ✅      | ✅      | —     | Complete            |
| Leave type CRUD                  | ✅      | ✅      | —     | Complete            |
| Industry onboarding              | ✅      | ✅      | —     | Complete            |
| Role-based dashboards            | ✅      | ✅      | —     | Complete            |
| **Real-time Location (Phase 1)** | ✅      | ✅      | ✅    | **Complete**        |
| - GeofenceService                | ✅      | —       | ✅    | Complete (12 tests) |
| - WebSocketManager               | ✅      | —       | ✅    | Complete (7 tests)  |
| - BackgroundLocationService      | —       | ✅      | —     | Complete            |
| - WebSocketService               | —       | ✅      | —     | Complete            |
| **UI/UX Redesign (Phase 2)**     | —       | ✅      | —     | **Complete**        |
| - Material 3 Design System       | —       | ✅      | —     | Complete            |
| - Reusable UI Components (7)     | —       | ✅      | —     | Complete            |
| - Skeleton Loaders               | —       | ✅      | —     | Complete            |
| - Global Error Handling          | —       | ✅      | —     | Complete            |
| **Infrastructure**               | ✅      | ✅      | ✅    | **Complete**        |
| - Podman Compose (dev + prod)    | ✅      | —       | —     | Complete            |
| - Migration Runner Container     | ✅      | —       | —     | Complete            |
| - Nginx Reverse Proxy            | ✅      | —       | —     | Complete            |
| - Pre-commit Hooks               | ✅      | ✅      | —     | Complete            |
| - Mock Seed Data                 | ✅      | —       | —     | Complete            |
| Email notifications              | —       | —       | —     | Not started         |
| File uploads                     | —       | —       | —     | Not started         |

---

## 🚀 Phase 1: Real-Time Location Tracking ✅ COMPLETE

### Backend Implementation (Go/Fiber)

#### 1. GeofenceService (`backend/services/geofence.go`)
- **Haversine Formula**: Accurate distance calculation between GPS coordinates
- **Validation Modes**: Strict (block out-of-radius), Warn (log but allow), Disabled
- **Work-from-Home Support**: Geofence disabled when employee has WFH leave
- **Test Coverage**: 12 passing tests including edge cases (NY to LA ~3944km)

#### 2. WebSocketManager (`backend/services/websocket.go`)
- **Connection Pool**: Thread-safe with `sync.RWMutex`
- **Online User Tracking**: Real-time connected users list
- **Broadcast/Unicast**: Send to all or specific users
- **Test Coverage**: 7 passing tests for connection management

#### 3. Location Controller Integration
- **Geofence Validation**: Before recording location pings
- **WFH Detection**: Queries leave_requests table for active WFH leaves
- **API Endpoint**: `POST /api/v1/location/ping` with geofence validation

#### 4. WebSocket Endpoint
- **Endpoint**: `/api/v1/location/ws` with JWT authentication
- **FiberWSClient Wrapper**: Implements WebSocketClient interface for Fiber's WebSocket
- **Real-time Broadcasting**: Location updates broadcast to managers/team members

### Frontend Implementation (Flutter)

#### 1. BackgroundLocationService
- **Periodic Tracking**: Every 5 minutes (normal), 30 minutes (battery saver)
- **Location Permissions**: Android/iOS permission handling
- **Offline Queue**: Stores pings when offline, syncs when reconnected
- **Auto-start**: Initializes on app launch

#### 2. WebSocketService
- **Auto-Reconnect**: Exponential backoff (1s → 2s → 4s → 8s → 16s max)
- **Message Streaming**: Broadcasts location updates to UI via Stream
- **Connection State**: Tracks connected/disconnected/reconnecting
- **Error Recovery**: Gracefully handles network failures

#### 3. LocationTrackingNotifier
- **Riverpod State Management**: StateNotifier pattern
- **Real-time Updates**: Listens to WebSocket stream, updates UI
- **Location List**: Maintains list of active employee locations

#### 4. Location Screen Integration
- **WebSocket Initialization**: Connects on screen mount
- **Live Map**: Shows real-time employee locations with markers
- **Auto-updates**: No manual refresh needed

### Key Technical Decisions

1. **Goqu ORM**: Use `.As("alias")` when joining tables to avoid ambiguous column errors
2. **SQLite Test DB**: Pure-Go driver (`modernc.org/sqlite`) for tests, no CGO required
3. **Fiber WebSocket**: Uses `gofiber/websocket/v2` package
4. **GPS Accuracy**: Haversine formula accurate within meters
5. **Battery Optimization**: 5-min interval balances accuracy and battery life

### Configuration

**Location Ping Frequency:**
- Normal mode: 5 minutes
- Battery saver mode: 30 minutes

**Geofence:**
- Default radius: Configurable per company
- Modes: Strict (block), Warn (log), Disabled
- WFH override: Auto-disables geofence on work-from-home days

**GPS History Retention:**
- 7 days (configurable)

---

## 🎨 Phase 2: UI/UX Redesign ✅ COMPLETE

### Design System (`frontend/lib/core/theme/app_theme.dart`)

**550+ lines, completely rewritten** - Professional Material 3 theme system

#### Color Palette
- **Primary**: Indigo (500: `#6366F1`, 600: `#4F46E5`)
- **Secondary**: Emerald (500: `#10B981`, 600: `#059669`)
- **Tertiary**: Amber (500: `#F59E0B`, 600: `#D97706`)
- **Error/Warning/Info/Success**: Full Material palette
- **Neutrals**: Grey scale (50-950)

#### Spacing System
```dart
static const double spacingXs = 4.0;
static const double spacingSm = 8.0;
static const double spacingMd = 16.0;
static const double spacingLg = 24.0;
static const double spacingXl = 32.0;
static const double spacing2xl = 48.0;
static const double spacing3xl = 64.0;
```

#### Border Radius System
```dart
static const double radiusXs = 4.0;
static const double radiusSm = 8.0;
static const double radiusMd = 12.0;
static const double radiusLg = 16.0;
static const double radiusXl = 20.0;
static const double radius2xl = 24.0;
static const double radiusFull = 9999.0;
```

#### Elevation System
- `elevationXs: 1.0` - Subtle lift
- `elevationSm: 2.0` - Cards
- `elevationMd: 4.0` - Raised cards
- `elevationLg: 8.0` - Floating action
- `elevationXl: 16.0` - Modals/dialogs

### UI Component Library (`frontend/lib/core/widgets/`)

#### 1. CustomButton (`custom_button.dart`)
**6 Variants:** Primary, Secondary, Outline, Text, Error, Success
**3 Sizes:** Small (36h), Medium (48h), Large (56h)
**Features:** Loading states, icon support, full width, disabled state

#### 2. CustomCard (`custom_card.dart`)
**3 Variants:** Elevated, Outlined, Filled
**Features:** Optional header/footer, padding customization, tap callbacks, CompactCard, InfoCard

#### 3. CustomTextField (`custom_text_field.dart`)
**Features:** Validation, password toggle, prefix/suffix icons, helper text, character counter, SearchTextField variant

#### 4. StatCard (`stat_card.dart`)
**Dashboard Metrics Card** with trend indicators, gradient backgrounds, icon support, CompactStatCard variant

#### 5. StatusBadge (`status_badge.dart`)
**5 Variants:** Primary, Success, Warning, Error, Info
**Features:** DotBadge, NumericBadge, icon support, custom colors

#### 6. AvatarWidget (`avatar_widget.dart`)
**Features:** Auto-generated colors from names, image/initials support, 4 sizes, OnlineStatusBadge, AvatarGroup

#### 7. EmptyState (`empty_state.dart`)
**Features:** Icon/illustration support, title + description, action button, ErrorStateWidget, LoadingStateWidget

#### 8. SkeletonLoader (`skeleton_loader.dart`)
**Reusable skeleton widgets** using `skeletonizer` package:
- `SkeletonListLoader` — For list items with avatars
- `SkeletonStatCardsLoader` — For grid of stat cards
- `SkeletonCardLoader` — For custom cards
- `SkeletonPunchCardLoader` — For attendance punch card
- `SkeletonLoader` — Generic wrapper

### Error Handling System

#### 1. Typed Error Classes (`frontend/lib/core/errors/app_error.dart`)

**7 Error Types:**
- `NetworkError` - API/connectivity failures (auto-converts DioException)
- `AuthError` - Authentication/authorization failures
- `ValidationError` - Input validation failures
- `StorageError` - Local storage failures
- `BusinessError` - Business logic violations
- `LocationError` - GPS/location failures
- `UnknownError` - Catch-all

#### 2. ErrorHandler Service (`frontend/lib/core/services/error_handler.dart`)

**Features:**
- Global Flutter error catching (`FlutterError.onError`)
- Platform error catching (`PlatformDispatcher.instance.onError`)
- In-memory error logging (last 100 errors with timestamps + stack traces)
- Error reporting hooks (Sentry/Crashlytics integration ready)
- Helper methods: `showErrorDialog()`, `showErrorSnackbar()`, `buildErrorWidget()`
- Context extensions: `context.showError()`, `context.showErrorDialog()`

#### 3. ErrorBoundary Widget (`frontend/lib/core/widgets/error_boundary.dart`)

**Features:**
- Catches errors in widget tree
- Custom error UI builder
- Reset functionality
- AsyncErrorBoundary for FutureBuilder/StreamBuilder
- Result<T> wrapper for safe operations

#### 4. Integration (`frontend/lib/main.dart`)

```dart
void main() {
  ErrorHandler.initialize();
  
  runApp(
    ErrorBoundary(
      child: ProviderScope(child: MyApp()),
    ),
  );
}
```

### Design Guidelines

**All new UI components MUST:**
1. Use `AppTheme.*` constants for spacing, colors, typography, radius
2. Support both light and dark themes
3. Handle loading, error, and empty states
4. Use Material 3 design principles
5. Be responsive (test on 360px width minimum)
6. Have minimum 48x48dp touch targets

**Error Handling MUST:**
1. Wrap all API calls with `Result<T>` or try-catch
2. Use typed AppError classes (never raw Exception)
3. Show user-friendly messages (no stack traces in UI)
4. Provide retry options where applicable
5. Log errors for debugging

### UI/UX Guidelines

- **Mobile-first**: Design for 360x640 minimum, scale up
- **Touch targets**: Minimum 48x48dp for all interactive elements
- **Typography**: Use consistent scale (12, 14, 16, 18, 20, 22, 24)
- **Spacing**: 4dp grid system (4, 8, 12, 16, 20, 24, 32)
- **Loading states**: Show skeleton loaders, never blank screens
- **Error states**: Always show retry button with clear error message
- **Empty states**: Use illustrations + call-to-action, never empty lists
- **Dark mode**: All screens must support both light and dark themes
- **Haptic feedback**: Use `HapticFeedback` on important actions
- **Transitions**: Use `Hero` animations for detail views, `PageTransition` for navigation

### Flutter Theming

- **Corporate Blue (Default)**: `#0A192F` deep navy, white, grey borders
- **Midnight (Dark Mode)**: `#000000` black, `#121212` grey, cyan/neon accents
- **Material You**: Dynamic OS colors (Android 12+)

---

## 🌟 Phase 4: X-Factor Operational Modules (Future — Not Current Focus)

These features elevate EmployeePro from a standard ERP into a high-engagement, highly secure operational platform. They strictly utilize the existing G-F-P (Go-Flutter-Postgres) stack and offline-first Drift architecture.

> **Status:** Planned. Not under active development. Current focus is on Phase 2 polish and stability.

### 4.1 Zero-Knowledge Company Vault

A secure, RBAC-protected module for sharing company secrets (AWS logins, shared credit cards, API keys) — replacing paid tools like 1Password for teams.

#### Architecture

- **Encryption Model:** Passwords are **never** sent in plain text. The Flutter app encrypts the payload using AES-256 with a company-specific master key derived locally on the device.
- **Backend Storage:** The Go backend stores only the encrypted cipher-string in a `company_vault` table. It has zero knowledge of the actual secrets.
- **Decryption:** Happens purely in memory on the device. The master key never leaves the device's secure storage.

#### Backend (`backend/`)

| Component | File | Description |
|-----------|------|-------------|
| Model | `models/vault.go` | `VaultEntry` struct with `id`, `company_id`, `title`, `encrypted_payload`, `created_by`, `created_at`, `updated_at` |
| Service | `services/vault_service.go` | CRUD operations, strict company isolation, RBAC enforcement |
| Controller | `controllers/api/v1/vault_controller.go` | Strictly requires `Owner` or `Admin` role claims from JWT |
| Migration | `database/migrations/XXX_create_company_vault.up.sql` | `company_vault` table with `encrypted_payload` (TEXT), `company_id` (FK), unique index on `(company_id, title)` |

**Table Schema:**
```sql
CREATE TABLE company_vault (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL REFERENCES companies(id),
    title TEXT NOT NULL,
    category TEXT NOT NULL,
    encrypted_payload TEXT NOT NULL,
    created_by TEXT NOT NULL REFERENCES employees(id),
    created_at TEXT NOT NULL DEFAULT NOW(),
    updated_at TEXT NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_vault_company ON company_vault(company_id);
```

#### Frontend (`frontend/lib/features/vault/`)

| Layer | File | Description |
|-------|------|-------------|
| Data | `data/models/vault_entry.dart` | Freezed model with `encryptedPayload` field |
| Data | `data/repositories/vault_repository.dart` | API calls for CRUD on vault entries |
| Domain | `domain/services/aes_service.dart` | AES-256-GCM encryption/decryption using `encrypt` package |
| Domain | `domain/services/key_derivation.dart` | PBKDF2 key derivation from company master password |
| Presentation | `presentation/providers/vault_provider.dart` | Riverpod StateNotifier for vault state |
| Presentation | `presentation/screens/vault_screen.dart` | List of vault entries, add/edit dialogs |
| Presentation | `presentation/widgets/vault_entry_card.dart` | Encrypted entry card with reveal-on-demand |

**Security Flow:**
1. Admin sets a company master password → stored in `flutter_secure_storage`
2. When creating a vault entry: plaintext → AES-256-GCM encrypt (key derived from master) → send `encrypted_payload` to backend
3. When reading: fetch `encrypted_payload` → decrypt locally → display in memory only (never written to disk)
4. Master password change: re-encrypt all entries locally, update backend in batch

**Key Packages:**
- `encrypt: ^5.0.0` — AES-256-GCM encryption
- `flutter_secure_storage: ^9.0.0` — Master key storage
- `pointycastle: ^3.7.0` — PBKDF2 key derivation

#### RBAC Matrix

| Action | Owner | Admin | Manager | Employee |
|--------|-------|-------|---------|----------|
| Create entry | ✅ | ✅ | ❌ | ❌ |
| View entries | ✅ | ✅ | ❌ | ❌ |
| Edit entry | ✅ | ✅ | ❌ | ❌ |
| Delete entry | ✅ | ✅ | ❌ | ❌ |
| Change master key | ✅ | ❌ | ❌ | ❌ |

---

### 4.2 Dynamic Offline-First Audit Checklists

Replaces expensive tools like iAuditor/SafetyCulture for retail, manufacturing, and hospitality audits.

#### Architecture

- **Backend:** Admins build checklist templates stored as `JSONB` in the `checklist_templates` Postgres table.
- **Frontend:** Templates are pulled into the Flutter app and cached locally.
- **Offline Execution:** Managers execute audits in areas with zero WiFi. Results and local image paths are saved to a local Drift SQLite database (`local_audits` table).
- **Sync:** Upon reconnection, the sync logic (reusing patterns from `BackgroundLocationService`) flushes completed audits to the Go backend, uploading images to MinIO.

#### Backend (`backend/`)

| Component | File | Description |
|-----------|------|-------------|
| Model | `models/checklist_template.go` | Template with `JSONB` schema definition |
| Model | `models/audit_result.go` | Completed audit results |
| Service | `services/checklist_service.go` | Template CRUD, result validation |
| Controller | `controllers/api/v1/checklist_controller.go` | Template management, result submission |
| Migration | `database/migrations/XXX_create_checklists.up.sql` | `checklist_templates` + `audit_results` tables |

**Table Schema:**
```sql
CREATE TABLE checklist_templates (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL REFERENCES companies(id),
    name TEXT NOT NULL,
    category TEXT NOT NULL,
    schema JSONB NOT NULL,
    version INTEGER NOT NULL DEFAULT 1,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TEXT NOT NULL DEFAULT NOW(),
    updated_at TEXT NOT NULL DEFAULT NOW()
);

CREATE TABLE audit_results (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL REFERENCES companies(id),
    template_id TEXT NOT NULL REFERENCES checklist_templates(id),
    executed_by TEXT NOT NULL REFERENCES employees(id),
    location_id TEXT,
    responses JSONB NOT NULL,
    score DECIMAL(5,2),
    status TEXT NOT NULL DEFAULT 'submitted',
    images JSONB,
    executed_at TEXT NOT NULL DEFAULT NOW(),
    synced_at TEXT
);
```

**Template JSONB Schema Example:**
```json
{
  "sections": [
    {
      "title": "Fire Safety",
      "questions": [
        {"id": "q1", "text": "Fire extinguishers accessible?", "type": "boolean", "required": true},
        {"id": "q2", "text": "Exit routes clear?", "type": "boolean", "required": true},
        {"id": "q3", "text": "Notes", "type": "text", "required": false}
      ]
    },
    {
      "title": "Electrical",
      "questions": [
        {"id": "q4", "text": "Panel inspection photo", "type": "photo", "required": true},
        {"id": "q5", "text": "Wiring condition", "type": "scale", "min": 1, "max": 5, "required": true}
      ]
    }
  ]
}
```

#### Frontend (`frontend/lib/features/audits/`)

| Layer | File | Description |
|-------|------|-------------|
| Data | `data/models/checklist_template.dart` | Freezed model for template schema |
| Data | `data/models/audit_response.dart` | Completed audit with responses |
| Data | `data/databases/local_audit_database.dart` | **Drift** SQLite database for offline storage |
| Data | `data/repositories/audit_repository.dart` | Dual-mode: Drift (offline) + API (online) |
| Data | `data/services/audit_sync_service.dart` | Background sync on reconnection |
| Domain | `domain/services/image_capture_service.dart` | Camera integration, local image storage |
| Presentation | `presentation/providers/audit_provider.dart` | Riverpod provider for audit state |
| Presentation | `presentation/screens/template_list_screen.dart` | Browse available audit templates |
| Presentation | `presentation/screens/audit_execution_screen.dart` | Fill out checklist offline |
| Presentation | `presentation/screens/audit_history_screen.dart` | View past audits, sync status |
| Presentation | `presentation/widgets/checklist_question_widget.dart` | Dynamic question renderer (boolean, text, photo, scale) |

**Offline Flow:**
1. App downloads templates → caches in Drift
2. Manager opens audit → fills questions (works 100% offline)
3. Photos stored locally in app cache directory
4. Audit saved to Drift with `status: 'pending_sync'`
5. Connectivity restored → `AuditSyncService` uploads results + images to backend
6. Backend stores in `audit_results`, images in MinIO, returns URLs
7. Drift record updated with `synced_at` timestamp

**Key Packages:**
- `drift: ^2.15.0` — Reactive SQLite for offline-first
- `drift_flutter: ^0.1.0` — Drift Flutter bindings
- `image_picker: ^1.0.0` — Camera/gallery for audit photos
- `connectivity_plus: ^6.0.0` — Network status monitoring

---

### 4.3 P2P Micro-Rewards (Kudos System)

A gamification engine to drive daily app engagement, replacing tools like Bonusly.

#### Architecture

- **Ledger Backend:** Utilizes the exact same immutable, double-entry pattern as the `payroll_ledger`. A `kudos_ledger` table tracks "Company Coins".
- **Automation:** A Go cron job runs on the 1st of every month, depositing 100 non-rollover allowance coins to every active employee.
- **Frontend:** Employees can tip peers from the Employee Directory or a Public Kudos Feed.
- **Redemption:** Coins can be redeemed via the Go API for extra leave days (auto-updates `leave_balances`) or company swag items.

#### Backend (`backend/`)

| Component | File | Description |
|-----------|------|-------------|
| Model | `models/kudos_ledger.go` | Immutable double-entry ledger |
| Model | `models/kudos_catalog.go` | Redeemable items catalog |
| Service | `services/kudos_service.go` | Transfer, redeem, balance queries |
| Service | `services/kudos_cron.go` | Monthly allowance distribution |
| Controller | `controllers/api/v1/kudos_controller.go` | Send, redeem, feed, balance endpoints |
| Migration | `database/migrations/XXX_create_kudos.up.sql` | `kudos_ledger` + `kudos_catalog` tables |

**Table Schema:**
```sql
CREATE TABLE kudos_ledger (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL REFERENCES companies(id),
    from_employee_id TEXT REFERENCES employees(id),
    to_employee_id TEXT NOT NULL REFERENCES employees(id),
    amount DECIMAL(10,2) NOT NULL,
    type TEXT NOT NULL,
    reference_type TEXT,
    reference_id TEXT,
    message TEXT,
    created_at TEXT NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_kudos_company ON kudos_ledger(company_id);
CREATE INDEX idx_kudos_employee ON kudos_ledger(to_employee_id);

CREATE TABLE kudos_catalog (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL REFERENCES companies(id),
    name TEXT NOT NULL,
    description TEXT,
    cost DECIMAL(10,2) NOT NULL,
    type TEXT NOT NULL,
    stock INTEGER,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TEXT NOT NULL DEFAULT NOW()
);
```

**Double-Entry Pattern (same as payroll_ledger):**
- Every transaction creates TWO rows: debit from sender, credit to receiver
- System allowance: `from_employee_id = NULL`, `type = 'allowance'`
- Balance = SUM(amount) WHERE `to_employee_id = ?`
- Immutable: no UPDATE/DELETE, only new corrective entries

**Monthly Cron Job:**
```go
func (svc *KudosCron) DistributeMonthlyAllowance() error {
    // 1. Get all active employees for company
    // 2. For each: INSERT INTO kudos_ledger (NULL, company_id, employee_id, 100, 'allowance', ...)
    // 3. Log distribution
}
```

#### Frontend (`frontend/lib/features/kudos/`)

| Layer | File | Description |
|-------|------|-------------|
| Data | `data/models/kudos_entry.dart` | Freezed model for ledger entry |
| Data | `data/models/kudos_catalog_item.dart` | Redeemable item model |
| Data | `data/repositories/kudos_repository.dart` | API calls for kudos operations |
| Presentation | `presentation/providers/kudos_provider.dart` | Riverpod provider for kudos state |
| Presentation | `presentation/screens/kudos_feed_screen.dart` | Public feed of kudos transactions |
| Presentation | `presentation/screens/kudos_catalog_screen.dart` | Browse redeemable items |
| Presentation | `presentation/screens/send_kudos_screen.dart` | Tip peer with message |
| Presentation | `presentation/widgets/kudos_balance_card.dart` | Gradient balance display |
| Presentation | `presentation/widgets/kudos_feed_item.dart` | Feed item with avatar, message, amount |

**Key Rules:**
- Coins expire at end of month (non-rollover)
- Minimum tip: 1 coin, Maximum tip per day: 10 coins
- Monthly allowance: 100 coins (configurable per company)
- Self-tipping: blocked

---

## 🔮 Phase 5: Elite Enterprise Integrations (Long-Term Vision)

These modules define the future state of EmployeePro. They utilize containerized, open-source AI and computer vision platforms to replace premium SaaS subscriptions. They are strictly local and self-hosted via Podman to ensure **zero data exfiltration**.

> **Status:** Visionary. Not under active development. Included for architectural planning.

### 5.1 Private AI ERP Assistant (Local LLMs)

Replaces proprietary AI copilots (Copilot, ChatGPT Enterprise). Allows employees to query their data using natural language: *"How many leaves do I have?"*, *"Who is on the marketing team?"*, *"Show me attendance anomalies this month."*

#### Architecture

- **Infrastructure:** **Ollama** deployed as an isolated Podman container on the same host as the Go backend.
- **Backend Integration:** The Go API acts as a secure proxy. It receives the natural language query, sanitizes it, sends it to the local Ollama container (running lightweight models like Llama 3 8B or Qwen 2.5 7B), and maps the LLM's intent to safe, read-only Goqu SQL queries.
- **Security:** 100% private. No company HR data is ever sent to OpenAI, Anthropic, Google, or any external API. All inference happens on-prem.

#### Infrastructure (`compose.ai.yml`)

```yaml
services:
  ollama:
    image: docker.io/library/ollama:latest
    container_name: employeepro-ollama
    restart: unless-stopped
    volumes:
      - ollama_data:/root/.ollama
    ports:
      - "127.0.0.1:11434:11434"
    deploy:
      resources:
        limits:
          memory: 8G
          cpus: "4"
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:11434"]
      interval: 30s
      timeout: 10s
      retries: 3

volumes:
  ollama_data:
```

#### Backend (`backend/`)

| Component | File | Description |
|-----------|------|-------------|
| Service | `services/ai_proxy.go` | Ollama HTTP client, query sanitization, response parsing |
| Service | `services/ai_query_builder.go` | Maps LLM intent → safe Goqu SQL queries |
| Controller | `controllers/api/v1/ai_controller.go` | `/ai/query` endpoint (authenticated) |
| Middleware | `middlewares/ai_rate_limit.go` | Rate limiting for AI queries |

**Query Flow:**
1. User sends: *"How many leaves does Emily have left?"*
2. Go backend sanitizes input (strip SQL injection attempts, validate company context)
3. Sends to Ollama with system prompt:
   ```
   You are an HR data assistant. Given a natural language query, return ONLY a JSON object with:
   - "table": the database table to query
   - "columns": columns to SELECT
   - "conditions": WHERE clause conditions
   - "explanation": human-readable explanation
   NEVER return raw SQL. NEVER access data outside the given company_id.
   ```
4. LLM returns structured intent → Go validates against allowed tables/columns whitelist
5. Go builds safe Goqu query → executes → returns results with LLM's natural language explanation
6. Response streamed to Flutter via Server-Sent Events (SSE)

**Security Guardrails:**
- Whitelist of allowed tables: `employees`, `leave_balances`, `attendance_summaries`, `tasks`, `departments`
- No write operations — read-only SELECT queries
- Company ID enforced from JWT — cross-company queries impossible
- Rate limited: 10 queries per minute per user
- Query logging for audit trail

#### Frontend (`frontend/lib/features/ai_assistant/`)

| Layer | File | Description |
|-------|------|-------------|
| Data | `data/repositories/ai_repository.dart` | SSE stream connection to `/ai/query` |
| Presentation | `presentation/providers/ai_provider.dart` | Riverpod provider for chat state |
| Presentation | `presentation/screens/ai_chat_screen.dart` | Chat interface with streaming responses |
| Presentation | `presentation/widgets/ai_message_bubble.dart` | Message bubble with data tables |
| Presentation | `presentation/widgets/ai_suggestion_chips.dart` | Quick suggestion chips |

**Key Packages:**
- `http: ^1.1.0` — SSE streaming support
- `markdown: ^7.2.0` — Render LLM responses with formatting
- `flutter_markdown: ^0.7.0` — Markdown widget for chat bubbles

---

### 5.2 Anti-Fraud Biometric Attendance (Facial Recognition)

Replaces expensive biometric hardware scanners and prevents "buddy punching" (one employee clocking in for another).

#### Architecture

- **Infrastructure:** **Exadel CompreFace** (open-source facial recognition) running in a Podman network alongside the Go backend and PostgreSQL.
- **Backend Integration:** When an employee attempts a punch-in via Flutter, the front-facing camera captures a frame. The Go backend receives the payload and proxies it to the CompreFace container to verify the face against the employee's registered profile picture stored in MinIO.
- **Execution:** Rejects the punch-in at the `attendance_service` layer if the confidence score is below the strict threshold (default: 85%).

#### Infrastructure (`compose.biometric.yml`)

```yaml
services:
  compreface-postgres-db:
    image: docker.io/library/postgres:15-alpine
    container_name: compreface-db
    environment:
      POSTGRES_DB: compreface
      POSTGRES_USER: compreface
      POSTGRES_PASSWORD: compreface_secret
    volumes:
      - compreface_db:/var/lib/postgresql/data

  compreface-api:
    image: docker.io/exadel/compreface-api:1.2.0
    container_name: compreface-api
    depends_on:
      - compreface-postgres-db
    environment:
      POSTGRES_HOST: compreface-postgres-db
      POSTGRES_PORT: 5432
      POSTGRES_DB: compreface
      POSTGRES_USER: compreface
      POSTGRES_PASSWORD: compreface_secret
      EXTERNAL_PROTOCOL: http
      EXTERNAL_PORT: 8000
    ports:
      - "127.0.0.1:8000:8000"

  compreface-ui:
    image: docker.io/exadel/compreface-ui:1.2.0
    container_name: compreface-ui
    depends_on:
      - compreface-api
    ports:
      - "127.0.0.1:8081:80"

volumes:
  compreface_db:
```

#### Backend (`backend/`)

| Component | File | Description |
|-----------|------|-------------|
| Service | `services/biometric_service.go` | CompreFace API client, face verification |
| Service | `services/face_registration.go` | Register employee face from profile photo |
| Controller | `controllers/api/v1/biometric_controller.go` | Face registration, verification endpoints |
| Integration | `services/attendance_service.go` | Modified punch-in to include biometric check |
| Migration | `database/migrations/XXX_add_biometric_config.up.sql` | `biometric_config` table |

**Punch-In Flow with Biometrics:**
1. Employee taps "Punch In" in Flutter app
2. Front camera captures frame → compressed to JPEG → sent to `POST /attendance/punch-in-biometric`
3. Go backend:
   a. Extracts employee ID from JWT
   b. Fetches employee's face_id from CompreFace
   c. Sends captured image to CompreFace `/api/v1/recognition/recognize`
   d. CompreFace returns: `{"subject": "employee_123", "confidence": 0.92}`
   e. If confidence >= threshold (85%): proceed with attendance punch-in
   f. If confidence < threshold: reject with `BiometricVerificationFailed` error
4. Response returned to Flutter: success or retry with guidance

**Face Registration Flow:**
1. Admin/employee uploads profile photo → stored in MinIO
2. Go backend sends photo to CompreFace `/api/v1/faces` → receives `face_id`
3. `face_id` stored in `employees.face_id` column
4. CompreFace trains model on registered faces

**Table Schema Addition:**
```sql
ALTER TABLE employees ADD COLUMN face_id TEXT;
ALTER TABLE employees ADD COLUMN face_registered_at TEXT;

CREATE TABLE biometric_config (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL REFERENCES companies(id),
    enabled BOOLEAN NOT NULL DEFAULT false,
    confidence_threshold DECIMAL(5,2) NOT NULL DEFAULT 85.00,
    allow_fallback BOOLEAN NOT NULL DEFAULT true,
    created_at TEXT NOT NULL DEFAULT NOW(),
    updated_at TEXT NOT NULL DEFAULT NOW()
);
```

#### Frontend (`frontend/lib/features/biometric/`)

| Layer | File | Description |
|-------|------|-------------|
| Data | `data/repositories/biometric_repository.dart` | API calls for face registration/verification |
| Data | `data/services/camera_service.dart` | Camera capture, image compression |
| Presentation | `presentation/providers/biometric_provider.dart` | Riverpod provider for biometric state |
| Presentation | `presentation/screens/face_registration_screen.dart` | Guided face capture for enrollment |
| Presentation | `presentation/screens/biometric_punch_screen.dart` | Camera view for punch-in verification |
| Presentation | `presentation/widgets/camera_overlay.dart` | Face detection overlay with guide frame |

**Key Packages:**
- `camera: ^0.10.0` — Front camera access
- `image: ^4.1.0` — Image compression before upload
- `permission_handler: ^11.0.0` — Camera permission

**Fallback Strategy:**
- If CompreFace is down and `allow_fallback = true`: allow punch-in with warning log
- If `allow_fallback = false`: show "Biometric system unavailable" error
- All fallback punches flagged for admin review

---

## 🐳 Infrastructure (Podman)

### Container Runtime

**Podman** is used instead of Docker. Fully compatible, daemonless, rootless.

```bash
# Podman registry config (required on first setup)
sudo tee /etc/containers/registries.conf > /dev/null << 'EOF'
unqualified-search-registries = ["docker.io"]

[[registry]]
prefix = "docker.io"
insecure = false
location = "docker.io"
EOF
```

### Development Stack (`compose.yaml`)

```
podman-compose up -d

Services:
  postgres  → localhost:5432
  redis     → localhost:6380
  api       → localhost:8080 (Go with air hot-reload)
  web       → localhost:3000 (Flutter web dev server)
  adminer   → localhost:8888 (optional, --profile tools)
```

### Production Stack (`compose.prod.yml`)

```
podman-compose -f compose.prod.yml up -d

Services:
  postgres  → localhost:5432 (with healthchecks, resource limits)
  redis     → localhost:6379 (with auth, maxmemory)
  migrate   → Runs migrations, exits (init container)
  api       → Go API (multi-stage build, non-root user)
  web       → Flutter web (nginx, SPA fallback)
  nginx     → localhost:80/443 (reverse proxy, rate limiting, gzip)
```

### Nginx Routing

| Path | Destination |
|------|-------------|
| `/api/*` | Go backend (port 8080) |
| `/health` | Go health check |
| `/*` | Flutter web (port 80) |

### Migration Management

```bash
# Migration CLI commands
make migrate-up          # Apply all pending migrations
make migrate-up 2        # Apply only 2 migrations
make migrate-down        # Revert 1 migration (safe default)
make migrate-down 3      # Revert 3 migrations
make migrate-status      # Show applied/pending with timestamps
make migrate-redo        # Rollback and re-apply last migration
```

**Tracking table:** `gorp_migrations` (auto-created by sql-migrate)

**Migration files:** `backend/database/migrations/` with `-- +migrate Up` / `-- +migrate Down` directives

### Mock Seed Data

Migration `000006_seed_mock_data.up.sql` seeds the database with realistic data:
- 1 company (TechNova Solutions)
- 3 branches (NYC HQ, SF Office, Austin Remote Hub)
- 5 departments, 3 shifts
- 10 employees (1 admin, 1 manager, 8 employees)
- 5 leave types with balances for all employees
- 7 leave requests (approved, pending, rejected)
- ~70 attendance summaries (last 10 business days)
- 4 projects with 10 team members
- 12 tasks across all statuses
- Payroll summaries and ledger entries for March 2025
- 6 calendar events, 30 location history records
- 5 overtime records, 4 reminders
- Attendance policies, audit events

**Login credentials:**
| Role | Email | Password |
|------|-------|----------|
| Admin | `sarah.chen@technova.com` | `Admin@123` |
| Manager | `marcus.j@technova.com` | `Manager@123` |
| Employee | `emily.r@technova.com` | `Employee@123` |

### Pre-commit Hooks

Located at `.git/hooks/pre-commit`:

1. **Flutter analyze** — Only fails on actual errors (not warnings/info)
2. **Flutter tests** — `flutter test`
3. **Go tests** — `go test ./... -short`
4. **golangci-lint** — 15+ linters on staged Go files only

**golangci-lint config** (`backend/.golangci.yaml` v2):
- Enabled: errcheck, govet, staticcheck, unused, ineffassign, misspell, unconvert, whitespace, gocritic, bodyclose, noctx, prealloc, unparam, wastedassign, gosec, errname, errorlint, copyloopvar, fatcontext
- Formatters: gofmt, goimports
- Test files excluded from: errcheck, gosec, noctx, unparam, bodyclose

---

## 📝 Makefile Commands

### Root Makefile (Project Root)

```bash
# Development
make up                 # podman-compose up -d
make down               # podman-compose down
make logs               # podman-compose logs -f
make rebuild            # podman-compose up -d --build

# Backend (Go)
make api                # Start Go API locally
make api-dev            # Start Go API with hot-reload
make api-test           # Run Go tests
make api-lint           # Run golangci-lint
make migrate-up [N]     # Run N migrations (default: all)
make migrate-down [N]   # Revert N migrations (default: 1)
make migrate-status     # Show migration status
make migrate-redo       # Redo last migration

# Frontend (Flutter)
make web                # Start Flutter web dev server
make web-test           # Run Flutter tests
make web-analyze        # Run Flutter analyze
make web-build          # Build Flutter web release
make web-build-apk      # Build Flutter APK

# Production
make prod-up            # Start production stack
make prod-down          # Stop production stack
make prod-logs          # Follow production logs
make prod-build         # Rebuild production images
make prod-migrate       # Run migrations in production

# Utilities
make clean              # Remove build artifacts
make setup              # Install all dependencies
```

### Backend Makefile

```bash
cd backend && make start-api         # go run app.go api
cd backend && make start-api-dev     # air hot-reload
cd backend && make test              # go test ./...
cd backend && make test-wo-cache     # clean cache + test
cd backend && make test-race         # go test -race -v ./...
cd backend && make migrate-up        # run up migrations
cd backend && make migrate-down      # revert migrations
cd backend && make migrate-status    # show migration status
cd backend && make migrate-redo      # redo last migration
cd backend && make build             # build binary
cd backend && make install           # optimized binary (-s -w)
```

---

## 🚀 Build Commands

```bash
# Backend
cd backend && go build -o employeepro .
./employeepro api

# Frontend
cd frontend && flutter build web --release
cd frontend && flutter build apk --release
cd frontend && flutter build ios --release
```

---

## 📝 AI Agent Rules

### Backend (Go)

1. **Follow Improwised flow exactly**: `routes/main.go` → `controllers/api/v1/` → `services/` → `models/`
2. **Every model needs**: Table const, struct with json/db/validate tags, `InitXxxModel(goqu)` func
3. **Every service needs**: Struct with model pointer, `NewXxxService(&model)` constructor
4. **Every controller needs**: Struct with service + logger, `NewXxxController(goqu, logger)` constructor
5. **Register routes in `routes/main.go`**: Create `setupXxxController()` func, call in `Setup()`
6. **Use JSend responses**: `utils.JSONSuccess/Fail/Error`
7. **Write `_test.go` first**: Use mockery for interfaces, testify for assertions
8. **Workers**: Implement `Handle() error`, register in `worker_handler.go`
9. **Constants**: Add all string literals to `constants/constant.go`
10. **Validation**: Use `validator.v9` tags on request structs in `pkg/structs/`

### Frontend (Flutter)

1. **Feature-first structure**: `features/<name>/` with `data/`, `domain/`, `presentation/` subfolders
2. **Riverpod for all state**: Never use `setState()` for data. Use `Provider`, `StateProvider`, `FutureProvider`, `StateNotifierProvider`
3. **Repository pattern**: API calls go through `data/repositories/`, not directly in screens
4. **Service layer**: `presentation/providers/` contains service classes that wrap API client
5. **AsyncValue everywhere**: All data states must handle `loading`, `error`, `data` via `.when()`
6. **Provider invalidation**: After mutations, call `ref.invalidate(relatedProvider)` to refresh data
7. **No hardcoded data**: Never use `Future.delayed` + fake objects in production screens
8. **Auth-aware**: Always check `authStateProvider.value` before making API calls
9. **Error handling (MANDATORY)**:
    - Wrap all operations with `Result<T>` or `ErrorBoundary`
    - Use typed `AppError` classes (NetworkError, AuthError, ValidationError, etc.)
    - Never show raw exceptions in UI
    - Provide retry options where applicable
    - Use `ErrorHandler.instance.showError(context, error)` for user feedback
10. **Mobile-first UI**:
    - **MUST** use `AppTheme.*` constants for spacing, colors, typography, radius
    - **MUST** use new UI component library (CustomButton, CustomCard, etc.)
    - Minimum touch target: 48x48dp
    - Use `SingleChildScrollView` to prevent overflow
    - `SafeArea` for all screens
    - Responsive: test on 360px width minimum
    - Dark mode support on all screens (Material 3)
11. **Loading states**: Use `SkeletonLoader` widgets, never blank screens
12. **Empty states**: Use `EmptyState` widget with icon + message + action
13. **Form validation**: Validate before API calls, use `CustomTextField` with validation
14. **Navigation**: Use named routes or push with proper context
15. **No private method access across classes**: Don't call `_privateMethod()` from outside the class

### General

16. **No comments unless asked**: Keep code clean and self-documenting
17. **Follow existing conventions**: Match naming, formatting, and patterns in the codebase
18. **Build before done**: Always verify `flutter analyze` and `flutter build web` pass
19. **No new dependencies without justification**: Check if existing packages can solve the problem
20. **Security first**: Never log tokens, passwords, or PII. Use secure storage for secrets

---

## 📝 Development Conventions

1. **TDD First**: Write tests before implementation for all new backend code
2. **SQLite for tests, PostgreSQL for production**: Never use CGO-dependent SQLite driver
3. **String timestamps in models**: Use `string` for DB-generated timestamps for cross-DB compatibility
4. **Pointers for nullable fields**: `*string`, `*float64` for columns that can be NULL
5. **Company scoping**: All business queries must include `company_id` filter
6. **Error handling**: Use `pkg/errors/` typed errors, never raw `errors.New()` in controllers
7. **RBAC**: Every protected endpoint must have `mw.Authenticated` + appropriate role middleware
8. **Feature-first Flutter**: New features go in `lib/features/<feature>/` with data/domain/presentation subdirs
9. **No Firebase**: This project is self-hosted. Remove Firebase dependencies.
10. **Open-source only**: No proprietary APIs, services, or libraries
11. **Podman over Docker**: All containers use Podman. Dockerfiles use fully-qualified image names.
12. **Pre-commit enforcement**: All commits run Flutter analyze, Flutter tests, Go tests, and golangci-lint

---

## 🔒 Open-Source Compliance

1. **Licenses only**: MIT, Apache 2.0, BSD (OSI-approved)
2. **Zero proprietary APIs**: No AWS managed services, Google Maps, Firebase Auth
3. **Mapping**: `flutter_map` + OpenStreetMap only
4. **Database**: PostgreSQL only
5. **Auth**: Internal JWT via boilerplate `pkg/jwt`
6. **Storage**: Local filesystem or MinIO

---

## ⚠️ Known Technical Risks (Flutter Frontend)

1. **Firebase gap**: Auth/Firestore declared but not wired — should be removed from pubspec.yaml
2. **File parsing**: `rootBundle.loadString()` assumes bundled assets, not external files
3. **Task model duplication**: Two task definitions need consolidation
4. **Hardcoded data**: Employee/salary values are static (seed data resolves this for dev)
5. **Legacy screens**: `lib/screens/` directory contains prototype UI not yet migrated to feature-first architecture
6. **Legacy Flutter tests**: `leave_models_test.dart` and `task_model_test.dart` have type mismatches from model changes

---

## 📋 Implementation Roadmap

### Phase 0-1 (Weeks 1-6): Backend + Core APIs ✅

- Scaffold Improwised boilerplate as backend
- PostgreSQL schema (33 tables, 6 migrations + seed data)
- Auth: JWT login/register
- Employee CRUD
- Attendance punch-in (idempotent)
- Payroll ledger (immutable, reversal pattern)
- Real-time location tracking (geofencing + WebSocket)

### Phase 2-3 (Weeks 7-14): Flutter Refactor ✅

- Riverpod state management migration
- Feature-first architecture restructure
- Material 3 design system
- UI component library
- Skeleton loaders
- Error handling system
- Offline-first (planned)

### Phase 4-6 (Weeks 15-24): Polish + Ship

- Email notification service
- File uploads (MinIO/S3)
- Performance + security hardening
- Open-source documentation
- CI/CD pipeline

---

## 📱 Flutter App Assessment

### Current State: ✅ Production-Ready (Core Features)
- Real API connectivity to Go backend
- Riverpod state management
- Material 3 design system
- Skeleton loaders for all loading states
- Comprehensive error handling
- Mock seed data for development testing

### Target State: ✅ Achieved (with remaining enhancements)

### Overall Rating

| Category | Score | Comments |
|----------|-------|----------|
| **UI/UX Design** | 9/10 | Modern Material 3, consistent design system |
| **Code Quality** | 8/10 | Feature-first, Riverpod, typed errors |
| **Architecture** | 8/10 | Clean separation, repository pattern |
| **Feature Completeness** | 8/10 | Core features connected to backend |
| **Security** | 7/10 | JWT auth, secure storage, error boundaries |
| **Performance** | 7/10 | Skeleton loaders, efficient state management |
| **Maintainability** | 8/10 | Reusable components, consistent patterns |

**Overall Score: 7.9/10** (production-ready core, enhancements in progress)

---

## 📞 Quick Start Commands

```bash
# Get dependencies
make setup

# Start everything (Podman)
make up

# Or run locally
make api          # Go on :8080
make web          # Flutter on :3000

# Migrations
make migrate-status
make migrate-up

# Production
make prod-up      # Full stack on :80 (nginx)
make prod-down

# Tests
make api-test     # Go tests
make web-test     # Flutter tests
```

---

## 📜 Session Changelog

### 2026-04-12
- MCP setup for OpenCode (git MCP configured)
- Session management rules added to AGENTS.md
- Created detailed CONTRIBUTING.md with contributor guidelines
- Updated README.md with improved human readability and technical context
- Created GitHub PR for merge: https://github.com/prit-007/temp-emp/pull/1
- Updated README.md feature matrix (removed duplicate section)
- **Phase 3 Started** - Created branch `feature/phase3-unimplemented-features`
- **Email Notifications** - Implemented backend with TDD (13 tests passing):
  - EmailQueue model + 5 tests
  - EmailService with SMTP + 8 tests
  - Database migrations for email_queue table
  - SMTP configuration in config
- Created PHASE3_TODO.md with detailed implementation plans
- All golangci-lint and pre-commit hooks passing

---

_This file consolidates all project documentation._
_Last Updated: 2026-04-12_
