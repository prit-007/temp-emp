# AGENTS.md - EmployeePro Monorepo Context

> **Purpose**: Unified knowledge base for all AI agents working on the EmployeePro project.
> Backend follows the **Improwised/golang-api** boilerplate exactly. Only relevant parts kept.

---

## 🎯 Executive Summary

EmployeePro is a cross-platform Employee Management System (EMS) transitioning from a Flutter prototype to a production-grade, open-source ERP.

- **Backend**: Go Fiber (Improwised/golang-api template)
- **Frontend**: Flutter (feature-first, Riverpod)
- **Database**: PostgreSQL (goqu query builder)
- **Real-time**: Watermill (Redis Pub/Sub) + Fiber WebSockets
- **Architecture**: Multi-company, multi-tenant, open-source ERP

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

### RBAC Matrix (Updated)

| Role                     | Permissions                                                        |
| ------------------------ | ------------------------------------------------------------------ |
| **Owner**                | Full company control, bulk import, payroll, member management      |
| **Admin**                | All employees, payroll, assign leads, global map view, bulk import |
| **Manager/Project Lead** | Team tasks, approve team leaves, team map view                     |
| **Employee**             | Punch in/out, own tasks, apply leave, own location                 |

RBAC enforced via `middlewares.Authenticated` + `middlewares.RequireRole()` on protected routes + role claim in JWT.

### Current Screen Status (as of 2026-04-04)

| Screen         | API Status          | UI/UX Status       | Notes                                                                             |
| -------------- | ------------------- | ------------------ | --------------------------------------------------------------------------------- |
| Tasks (Kanban) | ✅ WIRED            | ✅ Polished        | appflowy_board, full CRUD, drag-drop → API, bottom sheet details                  |
| Attendance     | ✅ WIRED            | ✅ Shimmer loading | punchIn/punchOut → real API, shimmer skeleton, ripple animation                   |
| Leave          | ✅ WIRED            | ✅ Swipe-to-cancel | leaveBalances, myLeaveRequests, createLeaveRequest, Dismissible cancel            |
| Payroll        | ✅ WIRED            | ⚠️ Basic           | Ledger fetch by month, approve/reverse providers exist                            |
| Location       | ✅ WIRED + REALTIME | 🚧 IN PROGRESS     | GPS real, pingLocation → API, WebSocket streaming, background service, geofencing |
| Profile        | ✅ WIRED            | ⚠️ Basic           | Uses authStateProvider, logout works, stub settings                               |
| Dashboard      | ✅ WIRED            | 🚧 IN PROGRESS     | Material 3 redesign, new StatCard components, error handling                      |

### UI/UX Packages Added (2026-04-04)

| Package              | Purpose                          | Used In                    |
| -------------------- | -------------------------------- | -------------------------- |
| `shimmer`            | Skeleton loading placeholders    | Attendance, Leave          |
| `flutter_animate`    | Declarative animations           | Available (Phase 2 target) |
| `flutter_slidable`   | Swipe-to-delete/edit             | Available                  |
| `lottie`             | JSON animations for empty states | Available                  |
| `badges`             | Notification badges              | Available                  |
| `skeletonizer`       | Auto skeleton from widgets       | Available                  |
| `page_transition`    | Smooth page animations           | Available                  |
| `fluttertoast`       | Better feedback than SnackBar    | Available                  |
| `geolocator`         | GPS tracking                     | Location feature (Phase 1) |
| `web_socket_channel` | Real-time streaming              | Location feature (Phase 1) |
| `flutter_map`        | Interactive maps                 | Location feature (Phase 1) |

---

## 🏗️ Monorepo Structure (Improwised Boilerplate Aligned)

```
employeepro-monorepo/
├── backend/                          # Go Fiber API (Improwised template)
│   ├── app.go                        # Entry point → cli.Init()
│   ├── go.mod                        # module github.com/employeepro/backend
│   ├── go.sum
│   ├── Makefile                      # start-api, test, migrate, build
│   ├── Dockerfile
│   ├── docker-compose.yaml           # PostgreSQL + Redis
│   ├── .env.example
│   ├── .env.testing
│   ├── .golangci.yaml
│   ├── .mockery.yaml                 # go generate mock generation
│   │
│   ├── cli/                          # Cobra command definitions
│   │   ├── main.go                   # rootCmd: api, migrate, worker, dead-letter-queue
│   │   ├── api.go                    # fiber.New() → database.Connect() → routes.Setup()
│   │   ├── migration.go              # migrate up/down via sql-migrate
│   │   ├── worker.go                 # watermill subscriber runner
│   │   ├── dead_letter_queue.go      # failed job reprocessor
│   │   └── workers/                  # Worker structs (Handle method)
│   │       ├── worker_handler.go     # RegisterWorkerStruct() registry
│   │       └── *.go                  # Individual workers
│   │
│   ├── config/                       # envconfig struct binding
│   │   ├── main.go                   # AppConfig, GetConfig(), LoadTestEnv()
│   │   ├── db.go                     # DBConfig (Dialect, Host, Port, etc.)
│   │   └── mq.go                     # MQConfig (Dialect, Redis/RabbitMQ/Kafka)
│   │
│   ├── constants/                    # Shared string/error constants
│   │   └── constant.go
│   │
│   ├── controllers/
│   │   └── api/
│   │       └── v1/                   # Versioned controllers
│   │           ├── auth_controller.go    # Login, token creation
│   │           ├── websocket_controller.go  # WebSocket handler (Phase 1)
│   │           ├── *_controller.go       # One per resource
│   │           └── *_controller_test.go  # Tests with mocked services
│   │
│   ├── database/
│   │   ├── main.go                   # Connect() → *goqu.Database (postgres/mysql/sqlite3)
│   │   └── migrations/               # sql-migrate files
│   │       ├── 000001_create_users.up.sql
│   │       └── 000001_create_users.down.sql
│   │
│   ├── middlewares/
│   │   ├── middleware.go              # Middleware{config, logger} struct + NewMiddleware()
│   │   ├── authenticated.go          # JWT cookie validation → c.Locals(ContextUid)
│   │   └── http_logger.go            # Request logging middleware
│   │
│   ├── models/                       # One file per table, goqu queries
│   │   └── user.go                   # UserModel{db *goqu.Database} + InitUserModel()
│   │
│   ├── services/                     # Business logic layer
│   │   ├── user.go                   # UserService{userModel} + NewUserService()
│   │   ├── geofence.go               # GeofenceService (Phase 1)
│   │   └── websocket.go              # WebSocketManager (Phase 1)
│   │
│   ├── routes/
│   │   └── main.go                   # Setup(app, goqu, logger, cfg) → register all routes
│   │
│   ├── pkg/                          # Reusable packages
│   │   ├── jwt/jwt.go                # CreateToken(), ParseToken() via lestrrat-go/jwx/v2
│   │   ├── watermill/
│   │   │   ├── publisher.go          # InitPublisher(), Publish(topic, workerStruct)
│   │   │   └── subscriber.go         # Subscriber with retry logic
│   │   ├── events/events.go          # EventBus (asaskevich/EventBus)
│   │   └── structs/
│   │       ├── requests.go           # ReqLoginUser, ReqRegisterUser, etc.
│   │       └── response.go           # Response structs
│   │
│   ├── utils/
│   │   ├── json_response.go          # JSONSuccess(), JSONFail(), JSONError() (jsend)
│   │   ├── password_hash.go          # bcrypt helpers
│   │   └── validator.go              # ValidatorErrorString()
│   │
│   ├── logger/main.go                # zap.NewRootLogger(debug, isDev)
│   ├── helpers/                      # Optional integrations (if needed)
│   └── assets/swagger.json           # Generated swagger docs
│
├── frontend/                         # Flutter Application
│   ├── lib/
│   │   ├── core/                     # API clients, themes, RBAC enums
│   │   │   ├── theme/
│   │   │   │   └── app_theme.dart    # Material 3 design system (Phase 2)
│   │   │   ├── widgets/              # Reusable UI components (Phase 2)
│   │   │   │   ├── custom_button.dart
│   │   │   │   ├── custom_card.dart
│   │   │   │   ├── custom_text_field.dart
│   │   │   │   ├── stat_card.dart
│   │   │   │   ├── status_badge.dart
│   │   │   │   ├── avatar_widget.dart
│   │   │   │   ├── empty_state.dart
│   │   │   │   └── error_boundary.dart
│   │   │   ├── errors/
│   │   │   │   └── app_error.dart    # Typed error classes (Phase 2)
│   │   │   ├── services/
│   │   │   │   └── error_handler.dart  # Global error handling (Phase 2)
│   │   │   └── core.dart              # Barrel export
│   │   ├── features/                 # Feature-first (Riverpod)
│   │   │   ├── auth/
│   │   │   ├── dashboard/
│   │   │   ├── attendance/
│   │   │   ├── kanban/
│   │   │   ├── leave/
│   │   │   ├── location/
│   │   │   │   ├── data/
│   │   │   │   │   └── services/
│   │   │   │   │       ├── background_location_service.dart  # Phase 1
│   │   │   │   │       └── websocket_service.dart            # Phase 1
│   │   │   │   └── presentation/
│   │   │   │       ├── providers/
│   │   │   │       │   └── realtime_location_provider.dart   # Phase 1
│   │   │   │       └── screens/
│   │   │   │           └── location_screen.dart
│   │   │   ├── payroll/
│   │   │   └── employee/
│   │   └── main.dart
│   └── test/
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
    // json: API response key
    // db: database column name (goqu)
    // validate: input validation
    // omitempty: hide empty fields in response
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
    // Protected routes: router.Get("/", middlewares.Authenticated, ctrl.GetXxx)
    return nil
}
```

### Middleware Pattern (`middlewares/`)

```go
type Middleware struct {
    config config.AppConfig
    logger *zap.Logger
}

func NewMiddleware(cfg config.AppConfig, logger *zap.Logger) Middleware {
    return Middleware{config: cfg, logger: logger}
}

// Method on Middleware struct serves as Fiber handler
func (m *Middleware) Authenticated(c *fiber.Ctx) error {
    token := c.Cookies(constants.CookieUser, "")
    if token == "" {
        return utils.JSONFail(c, http.StatusUnauthorized, constants.Unauthenticated)
    }
    claims, err := jwt.ParseToken(m.config, token)
    // ... validate → c.Locals(constants.ContextUid, claims.Subject())
    return c.Next()
}
```

### JSON Response Pattern (`utils/json_response.go`)

All responses use **JSend format** via `clevergo.tech/jsend`:

```go
// 2xx success
utils.JSONSuccess(c, http.StatusOK, data)

// 4xx client error (bad request, not found, unauthorized)
utils.JSONFail(c, http.StatusBadRequest, "message")

// 5xx server error
utils.JSONError(c, http.StatusInternalServerError, "error message")
```

### Config Pattern (`config/main.go`)

```go
type AppConfig struct {
    IsDevelopment bool        `envconfig:"IS_DEVELOPMENT"`
    Debug         bool        `envconfig:"DEBUG"`
    Env           string      `envconfig:"APP_ENV"`
    Port          string      `envconfig:"APP_PORT"`
    Secret        string      `envconfig:"JWT_SECRET"`
    DB            DBConfig
    MQ            MQConfig
}
```

### Worker Pattern (`cli/workers/`)

```go
type XxxWorker struct {
    FieldA string
    FieldB string
}

func (w XxxWorker) Handle() error {
    // Process the job
    return nil
}

// Register in worker_handler.go:
func RegisterWorkerStruct() []interface{} {
    return []interface{}{XxxWorker{}}
}

// Publish: pub.Publish("topic_name", XxxWorker{FieldA: "val"})
// Run:    go run app.go worker --topic topic_name --retry-count 3 --retry-delay 400
```

---

## 🔐 RBAC Matrix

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
| Image Picker     | `image_picker`                                                    | Profile photos                         |
| Permissions      | `permission_handler`                                              | Runtime permissions                    |
| CSV/Excel        | `csv`, `excel`                                                    | Report export                          |
| Network Image    | `cached_network_image`                                            | Image caching                          |
| Utils            | `intl`, `uuid`, `logger`, `freezed_annotation`, `json_annotation` | Formatting, IDs, logging, immutability |

### Recommended UI/UX Packages (Mobile-First)

| Purpose          | Package                            | Why                                                     |
| ---------------- | ---------------------------------- | ------------------------------------------------------- |
| Animations       | `flutter_animate`                  | Declarative animations for page transitions, list items |
| Shimmer Loading  | `shimmer`                          | Skeleton loading placeholders                           |
| Pull to Refresh  | `pull_to_refresh` or `refreshed`   | Better pull-to-refresh than built-in                    |
| Toast/Snack      | `fluttertoast` or `toastification` | Better feedback than SnackBar                           |
| Dialogs          | `flutter_smart_dialog`             | Non-blocking, queueable dialogs                         |
| Responsive       | `responsive_framework`             | Auto-adapt to phone/tablet/desktop                      |
| Lottie           | `lottie`                           | JSON animations for empty states, success               |
| Blur             | `flutter_blurhash` or `image`      | Image blur placeholders                                 |
| Skeleton         | `skeletonizer`                     | Auto skeleton from existing widgets                     |
| Swipe            | `flutter_slidable`                 | Swipe-to-delete/edit on list items                      |
| Staggered Grid   | `flutter_staggered_grid_view`      | Pinterest-style layouts                                 |
| Intro            | `introduction_screen`              | Onboarding screens                                      |
| Badges           | `badges`                           | Notification badges on icons                            |
| Empty States     | `empty_widget` or custom           | Better "no data" screens                                |
| Transitions      | `page_transition`                  | Smooth page animations                                  |
| Form Validation  | `formz` or `reactive_forms`        | Type-safe form validation                               |
| Search           | `flutter_typeahead`                | Autocomplete search fields                              |
| Image Cropping   | `image_cropper`                    | Profile photo editing                                   |
| Loading          | `loading_animation_widget`         | Custom loading indicators                               |
| Bottom Sheets    | `modal_bottom_sheet`               | iOS-style draggable sheets                              |
| Charts Enhanced  | `syncfusion_flutter_charts` (free) | Advanced charts if fl_chart insufficient                |
| Confetti         | `confetti`                         | Celebration animations for achievements                 |
| Ripple           | `simple_ripple_animation`          | Already used for punch button                           |
| Smooth Indicator | `smooth_page_indicator`            | Already used for onboarding                             |

**UI/UX Guidelines:**

- **Mobile-first**: Design for 360x640 minimum, scale up
- **Touch targets**: Minimum 48x48dp for all interactive elements
- **Typography**: Use consistent scale (12, 14, 16, 18, 20, 22, 24)
- **Spacing**: 4dp grid system (4, 8, 12, 16, 20, 24, 32)
- **Loading states**: Show shimmer/skeleton, never blank screens
- **Error states**: Always show retry button with clear error message
- **Empty states**: Use illustrations + call-to-action, never empty lists
- **Dark mode**: All screens must support both light and dark themes
- **Haptic feedback**: Use `HapticFeedback` on important actions
- **Transitions**: Use `Hero` animations for detail views, `PageTransition` for navigation

### Infrastructure

| Service    | Purpose                                 |
| ---------- | --------------------------------------- |
| PostgreSQL | Primary database                        |
| Redis      | MQ broker + WebSocket Pub/Sub + caching |

---

## 🚫 Boilerplate Features NOT Used

These exist in Improwised/golang-api but are **NOT** included in EmployeePro:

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

## 📋 Environment Variables (`.env.example`)

```env
IS_DEVELOPMENT=true
DEBUG=true
APP_PORT=127.0.0.1:3000
APP_ENV=local

# PostgreSQL
DB_DIALECT=postgres
DB_HOST=localhost
DB_PORT=5432
DB_USERNAME=employeepro
DB_PASSWORD=employeepro
DB_NAME=employeepro
DB_QUERYSTRING=sslmode=disable

# JWT
JWT_SECRET=<generate-secure-secret>

# Migration
MIGRATION_DIR=database/migrations

# Message Queue (Redis)
MQ_DIALECT=redis
REDIS_HOST=localhost:6379
CONSUMER_GROUP=employeepro
MQ_TRACK=true
MQ_DEBUG=false
DEAD_LETTER_QUEUE=employeepro_dead_queue
```

---

## 🧪 Testing Rules

### Backend TDD (Improwised Pattern)

1. **Test file location**: Same package as source (`*_test.go`)
2. **TestMain per package**: Initialize DB mocks, call `m.Run()`, cleanup
3. **Mockery**: `go generate ./...` generates mocks from interfaces
4. **Test env**: Load `.env.testing` via `config.LoadTestEnv()`
5. **Assertions**: `github.com/stretchr/testify/assert`

### Test Commands

```bash
make test              # Run all tests with coverage
make test-wo-cache     # Clean cache then test
```

### Frontend TDD

- Unit tests for all Riverpod providers/controllers
- Widget tests for key screens
- `flutter test` for full suite

---

## ⚡ Makefile Commands (Backend)

```bash
make start-api         # go run app.go api
make start-api-dev     # nodemon watch + reload
make test              # go test ./... with coverage
make test-wo-cache     # clean cache + test
make migrate file_name=create_xxx_table  # create migration files
make migrate-up        # run up migrations
make build app_name=employeepro  # build binary
make install app_name=employeepro  # optimized binary (-s -w ldflags)
make swagger-gen       # generate swagger docs
```

---

## 🧭 Flutter Theming

- **Corporate Blue (Default)**: `#0A192F` deep navy, white, grey borders
- **Midnight (Dark Mode)**: `#000000` black, `#121212` grey, cyan/neon accents
- **Material You**: Dynamic OS colors (Android 12+)

---

## 📋 Implementation Roadmap

### Phase 0-1 (Weeks 1-6): Backend + Core APIs

- Scaffold Improwised boilerplate as backend
- PostgreSQL schema (15+ tables, migrations)
- Auth: JWT login/register (`controllers/api/v1/auth_controller.go`)
- Employee CRUD (`models/employee.go` → `services/employee.go` → controller)
- Attendance punch-in (idempotent, 1000 concurrent tested)
- Payroll ledger (immutable, reversal pattern)

### Phase 2-3 (Weeks 7-14): Flutter Refactor

- Riverpod state management migration
- Feature-first architecture restructure
- WebSocket real-time (location tracking via Watermill Redis)
- Offline-first (Drift/SQLite + sync)

### Phase 4-6 (Weeks 15-24): Polish + Ship

- AI workflow agents
- Bank integrations
- Performance + security hardening
- Open-source documentation

---

## ⚠️ Known Technical Risks (Flutter Frontend)

1. **Firebase gap**: Auth/Firestore declared but not wired — will be removed
2. **File parsing**: `rootBundle.loadString()` assumes bundled assets, not external files
3. **Task model duplication**: Two task definitions need consolidation
4. **Hardcoded data**: Employee/salary values are static
5. **No auth flow**: App starts in admin dashboard bypassing login
6. **Placeholder tabs**: Multiple UI skeletons

---

## 🔒 Open-Source Compliance

1. **Licenses only**: MIT, Apache 2.0, BSD (OSI-approved)
2. **Zero proprietary APIs**: No AWS managed services, Google Maps, Firebase Auth
3. **Mapping**: `flutter_map` + OpenStreetMap only
4. **Database**: PostgreSQL only
5. **Auth**: Internal JWT via boilerplate `pkg/jwt`
6. **Storage**: Local filesystem or MinIO

---

## 📝 AI Agent Rules

### Backend (Go)

When generating code for this project:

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

When generating Flutter code:

1. **Feature-first structure**: `features/<name>/` with `data/`, `domain/`, `presentation/` subfolders
2. **Riverpod for all state**: Never use `setState()` for data. Use `Provider`, `StateProvider`, `FutureProvider`, `StateNotifierProvider`
3. **Repository pattern**: API calls go through `data/repositories/`, not directly in screens
4. **Service layer**: `presentation/providers/` contains service classes that wrap API client
5. **AsyncValue everywhere**: All data states must handle `loading`, `error`, `data` via `.when()`
6. **Provider invalidation**: After mutations, call `ref.invalidate(relatedProvider)` to refresh data
7. **No hardcoded data**: Never use `Future.delayed` + fake objects in production screens
8. **Auth-aware**: Always check `authStateProvider.value` before making API calls
9. **Error handling (MANDATORY - Phase 2)**:
    - Wrap all operations with `Result<T>` or `ErrorBoundary`
    - Use typed `AppError` classes (NetworkError, AuthError, ValidationError, etc.)
    - Never show raw exceptions in UI
    - Provide retry options where applicable
    - Use `ErrorHandler.instance.showError(context, error)` for user feedback
10. **Mobile-first UI (Phase 2)**:
    - **MUST** use `AppTheme.*` constants for spacing, colors, typography, radius
    - **MUST** use new UI component library (CustomButton, CustomCard, etc.)
    - Minimum touch target: 48x48dp
    - Use `SingleChildScrollView` to prevent overflow
    - `SafeArea` for all screens
    - Responsive: test on 360px width minimum
    - Dark mode support on all screens (Material 3)
11. **Loading states**: Use `LoadingStateWidget` or shimmer, never blank screens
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

## 🚀 Phase 1: Real-Time Location Tracking (2026-04-04) ✅ COMPLETE

### Overview
Implemented comprehensive GPS tracking system with geofencing, real-time updates via WebSockets, and background location services.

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
- **Files**: `backend/services/location.go`, `backend/controllers/api/v1/location_controller.go`

#### 4. WebSocket Endpoint
- **Endpoint**: `/api/v1/location/ws` with JWT authentication
- **FiberWSClient Wrapper**: Implements WebSocketClient interface for Fiber's WebSocket
- **Real-time Broadcasting**: Location updates broadcast to managers/team members
- **Files**: `backend/controllers/api/v1/websocket_controller.go`, `backend/routes/main.go`

### Frontend Implementation (Flutter)

#### 1. BackgroundLocationService
- **Periodic Tracking**: Every 5 minutes (normal), 30 minutes (battery saver)
- **Location Permissions**: Android/iOS permission handling
- **Offline Queue**: Stores pings when offline, syncs when reconnected
- **Auto-start**: Initializes on app launch
- **File**: `frontend/lib/features/location/data/services/background_location_service.dart`

#### 2. WebSocketService
- **Auto-Reconnect**: Exponential backoff (1s → 2s → 4s → 8s → 16s max)
- **Message Streaming**: Broadcasts location updates to UI via Stream
- **Connection State**: Tracks connected/disconnected/reconnecting
- **Error Recovery**: Gracefully handles network failures
- **File**: `frontend/lib/features/location/data/services/websocket_service.dart`

#### 3. LocationTrackingNotifier
- **Riverpod State Management**: StateNotifier pattern
- **Real-time Updates**: Listens to WebSocket stream, updates UI
- **Location List**: Maintains list of active employee locations
- **Auto-refresh**: Updates when new location data arrives
- **File**: `frontend/lib/features/location/presentation/providers/realtime_location_provider.dart`

#### 4. Location Screen Integration
- **WebSocket Initialization**: Connects on screen mount
- **Live Map**: Shows real-time employee locations with markers
- **Auto-updates**: No manual refresh needed
- **File**: `frontend/lib/features/location/presentation/screens/location_screen.dart`

### Key Technical Decisions

1. **Goqu ORM**: Use `.As("alias")` when joining tables to avoid ambiguous column errors
2. **SQLite Test DB**: Pure-Go driver (`modernc.org/sqlite`) for tests, no CGO required
3. **Fiber WebSocket**: Uses `gofiber/websocket/v2` package
4. **GPS Accuracy**: Haversine formula accurate within meters
5. **Battery Optimization**: 5-min interval balances accuracy and battery life

### API Endpoints Added

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/v1/location/ping` | Record employee GPS ping (with geofence validation) |
| GET | `/api/v1/location/active` | Get all active employee locations (for managers) |
| WS | `/api/v1/location/ws` | WebSocket endpoint for real-time location streaming |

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

### Test Results

```
backend/services:
  ✅ geofence_test.go     12 tests passing
  ✅ websocket_test.go     7 tests passing
  
Total: 19 new tests, all passing
```

### Git Commits (Phase 1)

1. `8d57d8f` - Add GeofenceService with Haversine formula
2. `239342e` - Add WebSocketManager with connection pool
3. `0029bdb` - Integrate geofence validation in Location Controller
4. `1172557` - Add WebSocket endpoint with JWT auth
5. `28fb440` - Add BackgroundLocationService and WebSocketService (Flutter)
6. `28fb440` - Add LocationTrackingNotifier with Riverpod
7. `227d0c1` - Integrate WebSocket in Location Screen

---

## 🎨 Phase 2: UI/UX Redesign (2026-04-04) 🚧 IN PROGRESS

### Overview
Complete Material 3 design system overhaul with reusable component library, comprehensive error handling, and modern UI patterns.

### Design System (`frontend/lib/core/theme/app_theme.dart`)

**550+ lines, completely rewritten** - Professional Material 3 theme system

#### Color Palette
- **Primary**: Indigo (500: `#6366F1`, 600: `#4F46E5`)
- **Secondary**: Emerald (500: `#10B981`, 600: `#059669`)
- **Tertiary**: Amber (500: `#F59E0B`, 600: `#D97706`)
- **Error/Warning/Info/Success**: Full Material palette
- **Neutrals**: Grey scale (50-950)

#### Spacing System (8 levels)
```dart
static const double spacingXs = 4.0;   // Tight spacing
static const double spacingSm = 8.0;   // Small gaps
static const double spacingMd = 16.0;  // Default spacing
static const double spacingLg = 24.0;  // Section spacing
static const double spacingXl = 32.0;  // Large sections
static const double spacing2xl = 48.0; // Page sections
static const double spacing3xl = 64.0; // Hero sections
```

#### Border Radius System (7 levels)
```dart
static const double radiusXs = 4.0;   // Subtle rounding
static const double radiusSm = 8.0;   // Small elements
static const double radiusMd = 12.0;  // Cards, buttons
static const double radiusLg = 16.0;  // Large cards
static const double radiusXl = 20.0;  // Modals
static const double radius2xl = 24.0; // Bottom sheets
static const double radiusFull = 9999.0; // Circular
```

#### Elevation System (5 levels)
- `elevationXs: 1.0` - Subtle lift
- `elevationSm: 2.0` - Cards
- `elevationMd: 4.0` - Raised cards
- `elevationLg: 8.0` - Floating action
- `elevationXl: 16.0` - Modals/dialogs

#### Typography (Material 3)
- Display: Large (57/64), Medium (45/52), Small (36/44)
- Headline: Large (32/40), Medium (28/36), Small (24/32)
- Title: Large (22/28), Medium (16/24), Small (14/20)
- Label: Large (14/20), Medium (12/16), Small (11/16)
- Body: Large (16/24), Medium (14/20), Small (12/16)

#### Gradients
```dart
static const LinearGradient primaryGradient = LinearGradient(
  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
);
static const LinearGradient successGradient = LinearGradient(
  colors: [Color(0xFF10B981), Color(0xFF059669)],
);
// ... error, warning, info gradients
```

### UI Component Library (`frontend/lib/core/widgets/`)

#### 1. CustomButton (`custom_button.dart`) - 350+ lines
**6 Variants:** Primary, Secondary, Outline, Text, Error, Success

**3 Sizes:** Small (36h), Medium (48h), Large (56h)

**Features:** Loading states, icon support, full width, disabled state, CustomIconButton variant

#### 2. CustomCard (`custom_card.dart`) - 220+ lines
**3 Variants:** Elevated, Outlined, Filled

**Features:** Optional header/footer, padding customization, tap callbacks, CompactCard, InfoCard

#### 3. CustomTextField (`custom_text_field.dart`) - 260+ lines
**Features:** Validation, password toggle, prefix/suffix icons, helper text, character counter, SearchTextField variant

#### 4. StatCard (`stat_card.dart`) - 240+ lines
**Dashboard Metrics Card** with trend indicators, gradient backgrounds, icon support, CompactStatCard variant

#### 5. StatusBadge (`status_badge.dart`) - 180+ lines
**5 Variants:** Primary, Success, Warning, Error, Info

**Features:** DotBadge, NumericBadge, icon support, custom colors

#### 6. AvatarWidget (`avatar_widget.dart`) - 300+ lines
**Features:** Auto-generated colors from names, image/initials support, 4 sizes, OnlineStatusBadge, AvatarGroup

#### 7. EmptyState (`empty_state.dart`) - 200+ lines
**Features:** Icon/illustration support, title + description, action button, ErrorStateWidget, LoadingStateWidget

### Error Handling System

#### 1. Typed Error Classes (`frontend/lib/core/errors/app_error.dart`) - 280+ lines

**7 Error Types:**
- `NetworkError` - API/connectivity failures (auto-converts DioException)
- `AuthError` - Authentication/authorization failures
- `ValidationError` - Input validation failures
- `StorageError` - Local storage failures
- `BusinessError` - Business logic violations
- `LocationError` - GPS/location failures
- `UnknownError` - Catch-all

**DioException Conversion:**
```dart
factory AppError.fromDioException(DioException e) {
  switch (e.response?.statusCode) {
    case 400: return ValidationError(message: 'Invalid request');
    case 401: return AuthError.unauthorized();
    case 403: return AuthError.forbidden();
    case 404: return NetworkError(message: 'Not found');
    case 500: return NetworkError(message: 'Server error');
    default: return UnknownError(error: e);
  }
}
```

#### 2. ErrorHandler Service (`frontend/lib/core/services/error_handler.dart`) - 260+ lines

**Features:**
- Global Flutter error catching (`FlutterError.onError`)
- Platform error catching (`PlatformDispatcher.instance.onError`)
- In-memory error logging (last 100 errors with timestamps + stack traces)
- Error reporting hooks (Sentry/Crashlytics integration ready)
- Helper methods: `showErrorDialog()`, `showErrorSnackbar()`, `buildErrorWidget()`
- Context extensions: `context.showError()`, `context.showErrorDialog()`

#### 3. ErrorBoundary Widget (`frontend/lib/core/widgets/error_boundary.dart`) - 220+ lines

**Features:**
- Catches errors in widget tree
- Custom error UI builder
- Reset functionality
- AsyncErrorBoundary for FutureBuilder/StreamBuilder
- Result<T> wrapper for safe operations

```dart
ErrorBoundary(
  child: MyApp(),
  onError: (error, stackTrace) => print('Error: $error'),
)

final result = await Result.from(() => riskyOperation());
result.when(
  success: (data) => print('Success: $data'),
  failure: (error) => print('Error: $error'),
);
```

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

### Barrel Export (`frontend/lib/core/core.dart`)

Convenient single import for all core utilities:
```dart
import 'package:employeepro/core/core.dart';
```

### Git Commits (Phase 2)

1. `a026967` - Complete Material 3 theme system overhaul
2. `8538175` - Add 7 reusable UI components + error handling system
3. `e3eecf5` - Add core barrel export file

### Next Steps (Phase 2)

1. ✅ Design system - COMPLETE
2. ✅ UI component library - COMPLETE
3. ✅ Error handling system - COMPLETE
4. 🚧 **Update documentation** - IN PROGRESS
5. ⏳ Redesign login screen
6. ⏳ Redesign dashboard screens
7. ⏳ Add animations with `flutter_animate`
8. ⏳ Test error handling across all scenarios

---

## 🏢 Multi-Company Architecture (2026-04-03)

### Database Schema

- **companies** table: id, name, slug (unique), description, owner_id, status, settings (JSONB)
- **company_members** table: id, company_id, employee_id, role, status, joined_at, left_at
- **All business tables** have `company_id` foreign key for data isolation

### JWT Token Structure

```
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

### Bulk Employee Import

- **Endpoints**: `GET /employees/import/template`, `POST /employees/import/preview`, `POST /employees/import/execute`
- **Formats**: CSV, XLSX, XLS (via `github.com/xuri/excelize/v2`)
- **Process**: Parse → Validate → Preview → Execute
- **Auto-generated passwords**: 12-char secure random passwords for imported employees
- **Max 1000 rows** per import
- **Requires**: Admin/Owner role + company context

### Flutter Company Flow

1. **AuthGate**: After login → **CompanyGate** checks `selectedCompanyProvider`
2. **No company selected**: Shows `CompanySelectionScreen` (list + create dialog)
3. **Company selected**: Shows `DashboardScreen` with `CompanySwitcher` in AppBar
4. **CompanySwitcher**: Tap to open company selection, switch between companies
5. **Persistence**: Selected company stored in `FlutterSecureStorage`

### New Backend Files

- `models/company.go` - Company + CompanyMember models
- `models/employee_import.go` - Import record/result models
- `services/company.go` - Company CRUD + membership management
- `services/employee_import.go` - CSV/Excel parsing, validation, bulk insert
- `controllers/api/v1/company_controller.go` - Company endpoints
- `controllers/api/v1/employee_import_controller.go` - Bulk import endpoints
- `pkg/errors/errors.go` - Comprehensive error handling
- `middlewares/error_handler.go` - Error handler + panic recovery
- `database/migrations/000002_create_multi_company_schema.up.sql` - Multi-company migration

### Updated Backend Files

- `pkg/jwt/jwt.go` - Added company_id + role claims
- `middlewares/authenticated.go` - Extract company_id + role from JWT, support Bearer tokens
- `middlewares/rbac.go` - Fixed to read role from JWT claims (was reading subject)
- `constants/constant.go` - Added company context keys, error messages, roles
- `routes/main.go` - Added company + import routes, error handler, panic recovery
- `cli/api.go` - Full graceful shutdown for all resources
- All controllers: Extract `company_id` from `c.Locals(constants.ContextCompanyId)`
- All models/services: Accept `companyID` parameter for data isolation

### New Flutter Files

- `features/company/data/models/company.dart` - Company model
- `features/company/presentation/providers/company_provider.dart` - Company state management
- `features/company/presentation/screens/company_selection_screen.dart` - Company picker
- `features/company/presentation/screens/company_create_dialog.dart` - Create company form
- `features/company/presentation/widgets/company_switcher.dart` - AppBar company switcher
- `features/employee_import/` - Bulk import feature (models, repository, provider, screen)

### Environment Variables (Updated)

```env
# Multi-Company
DEFAULT_COMPANY_ID=
ALLOW_AUTO_CREATE_COMPANY=true
```

---

## 🏭 Industry-Agnostic Architecture (2026-04-04)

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

### New Database Tables

- `company_settings` — Industry, size, timezone, currency, fiscal year, attendance policy (JSONB), payroll config (JSONB), features (JSONB)
- `shifts` — Configurable shifts per company (name, code, start/end time, grace period, color)
- `employee_shifts` — Employee-shift assignments with effective dates
- `overtime_records` — Overtime with type, rate multiplier, approval workflow
- `branches` — Multi-location support with geofencing (lat/lng/radius)
- `org_units` — Hierarchical departments/divisions/teams (parent_id tree)
- `attendance_policies` — Customizable attendance rules per company
- `location_history` — Detailed GPS history with accuracy, altitude, speed
- `company_locations` — Office locations with geofence radius
- `calendar_events` — Company-wide events (holidays, birthdays, meetings, deadlines)
- `reminders` — Scheduled notifications per user
- `projects` — Project tracking with budget, dates, status
- `project_members` — Project team assignments
- `reports` — Generated reports with parameters and file URLs

### New Employee Fields

- `branch_id` — Assigned branch
- `shift_id` — Assigned shift
- `employee_code` — Company-specific employee ID
- `date_of_birth`, `gender` — Personal info
- `emergency_contact_name`, `emergency_contact_phone`
- `employment_type` — full_time, part_time, contract, intern
- `hourly_rate` — For payroll calculations

### New Backend Files

- `models/company_settings.go` — CompanySettings, Shift, OvertimeRecord, Branch, OrgUnit, AttendancePolicy
- `models/calendar.go` — CalendarEvent, Reminder
- `models/reports.go` — Report, AttendanceReport, PayrollReport, LeaveReport, CompanySummary
- `models/project.go` — Project, ProjectMember
- `models/password_reset.go` — PasswordReset token model
- `services/company_settings.go` — Full service + GetIndustryDefaults() for 8 industries
- `services/calendar.go` — Calendar service
- `services/reports.go` — Report service
- `services/password_reset.go` — Password reset service
- `controllers/api/v1/company_settings_controller.go` — Settings, shifts, overtime, branches, org units
- `controllers/api/v1/calendar_controller.go` — Calendar events + reminders
- `controllers/api/v1/report_controller.go` — Reports (summary, attendance, leave, payroll)
- `controllers/api/v1/project_controller.go` — Projects + members
- `controllers/api/v1/password_reset_controller.go` — Password reset
- `controllers/api/v1/leave_type_controller.go` — Leave type CRUD
- `database/migrations/000003_create_password_resets.up.sql`
- `database/migrations/000004_create_location_calendar_reports.up.sql`
- `database/migrations/000005_create_industry_agnostic_schema.up.sql`

### New Flutter Files

- `features/settings/` — Company settings (5 tabs: General, Shifts, Branches, Org Chart, Industry)
- `features/overtime/` — Overtime tracking with request/approve/reject
- `features/org_chart/` — Hierarchical org chart visualization
- `features/onboarding/` — 4-step industry setup wizard
- `features/calendar/` — Company calendar with event creation
- `features/reports/` — Reports screen (Summary, Attendance, Leave, Payroll)
- `features/manager/` — Manager dashboard with team management
- `features/admin/` — Admin dashboard with 9-card grid
- `features/leave/presentation/screens/leave_type_management_screen.dart` — Admin leave type CRUD
- `core/api/endpoints.dart` — Added settings, shifts, branches, orgTree, overtime, calendar, reports

### Test Infrastructure

- `testutil/testdb.go` — SQLite in-memory test DB with pure-Go driver (`modernc.org/sqlite`)
- `testutil/fixtures.go` — Test fixtures (owner, admin, manager, employee, company, tasks)
- **80+ tests** across models, services, JWT, middlewares, utils — all passing
- Tests use `modernc.org/sqlite` (no CGO required)
- Production uses PostgreSQL

### SQLite Compatibility

All models use `string` for DB-generated timestamps (not `time.Time`) and pointers for nullable fields. This ensures compatibility with both SQLite (tests) and PostgreSQL (production).

### Model Conventions

- Timestamps: `string` for DB-generated fields (CreatedAt, UpdatedAt)
- Nullable fields: `*string`, `*float64`, `*time.Time` for columns that can be NULL
- User fields: `Phone *string`, `DepartmentID *string`, `ManagerID *string`
- Task fields: `Description *string`, `Category *string`, `Deadline *string`, `EstimatedHours *float64`, `SpentHours *float64`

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
| - Location Controller            | ✅      | ✅      | —     | Complete            |
| **UI/UX Redesign (Phase 2)**     | —       | ✅      | —     | **In Progress**     |
| - Material 3 Design System       | —       | ✅      | —     | Complete            |
| - Reusable UI Components (7)     | —       | ✅      | —     | Complete            |
| - Global Error Handling          | —       | ✅      | —     | Complete            |
| - Screen Redesigns               | —       | 🚧      | —     | In Progress         |
| Email notifications              | —       | —       | —     | Not started         |
| File uploads                     | —       | —       | —     | Not started         |

---

## 🧪 Testing Commands

```bash
# Backend (all tests)
cd backend && go test ./... -v -count=1

# Backend (specific packages)
go test ./models/... -v -count=1
go test ./services/... -v -count=1
go test ./pkg/jwt/... -v -count=1
go test ./middlewares/... -v -count=1

# Frontend
cd frontend && flutter analyze
cd frontend && flutter test
```

---

## 🚀 Build Commands

```bash
# Backend
cd backend && go build -buildvcs=false -o employeepro ./main.go
./employeepro api

# Frontend
cd frontend && flutter build web --release
cd frontend && flutter build apk --release
cd frontend && flutter build ios --release
```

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

---

_Compiled from TODO.md, PROJECT_CURRENT_STATE.md, README.md + Improwised/golang-api source_
_Last Updated: 2026-04-04_
