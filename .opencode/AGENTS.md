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

| Role | Permissions |
|------|-------------|
| **Owner** | Full company control, bulk import, payroll, member management |
| **Admin** | All employees, payroll, assign leads, global map view, bulk import |
| **Manager/Project Lead** | Team tasks, approve team leaves, team map view |
| **Employee** | Punch in/out, own tasks, apply leave, own location |

RBAC enforced via `middlewares.Authenticated` + `middlewares.RequireRole()` on protected routes + role claim in JWT.

### Current Screen Status (as of 2026-04-03)

| Screen | API Status | UI/UX Status | Notes |
|--------|-----------|--------------|-------|
| Tasks (Kanban) | ✅ WIRED | ✅ Polished | appflowy_board, full CRUD, drag-drop → API, bottom sheet details |
| Attendance | ✅ WIRED | ✅ Shimmer loading | punchIn/punchOut → real API, shimmer skeleton, ripple animation |
| Leave | ✅ WIRED | ✅ Swipe-to-cancel | leaveBalances, myLeaveRequests, createLeaveRequest, Dismissible cancel |
| Payroll | ✅ WIRED | ⚠️ Basic | Ledger fetch by month, approve/reverse providers exist |
| Location | ✅ WIRED | ⚠️ Basic | GPS real, pingLocation → API, activeLocations from server |
| Profile | ✅ WIRED | ⚠️ Basic | Uses authStateProvider, logout works, stub settings |
| Dashboard | ✅ WIRED | ⚠️ Basic | Bottom nav routing to all screens |

### UI/UX Packages Added (2026-04-03)

| Package | Purpose | Used In |
|---------|---------|---------|
| `shimmer` | Skeleton loading placeholders | Attendance, Leave |
| `flutter_animate` | Declarative animations | Available |
| `flutter_slidable` | Swipe-to-delete/edit | Available |
| `lottie` | JSON animations for empty states | Available |
| `badges` | Notification badges | Available |
| `skeletonizer` | Auto skeleton from widgets | Available |
| `page_transition` | Smooth page animations | Available |
| `fluttertoast` | Better feedback than SnackBar | Available |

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
│   │   └── user.go                   # UserService{userModel} + NewUserService()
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
│   │   ├── features/                 # Feature-first (Riverpod)
│   │   │   ├── auth/
│   │   │   ├── dashboard/
│   │   │   ├── attendance/
│   │   │   ├── kanban/
│   │   │   ├── leave/
│   │   │   ├── location/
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

| Purpose | Package | Notes |
|---------|---------|-------|
| HTTP Framework | `github.com/gofiber/fiber/v2` | Core web server |
| WebSocket | `github.com/gofiber/contrib/websocket` | Real-time location |
| DB Driver | `github.com/lib/pq` | PostgreSQL |
| Query Builder | `github.com/doug-martin/goqu/v9` | SQL abstraction |
| JWT | `github.com/lestrrat-go/jwx/v2` | Token create/parse (boilerplate pkg/jwt) |
| CLI | `github.com/spf13/cobra` | Command system |
| Config | `github.com/kelseyhightower/envconfig` | Env → struct |
| Env Loader | `github.com/joho/godotenv` | .env file loading |
| Logger | `go.uber.org/zap` | Structured logging |
| Response | `clevergo.tech/jsend` | JSend JSON format |
| Validation | `gopkg.in/go-playground/validator.v9` | Input validation |
| MQ | `github.com/ThreeDotsLabs/watermill` | Message queue abstraction |
| MQ Redis | `github.com/ThreeDotsLabs/watermill-redisstream` | Redis MQ backend |
| Events | `github.com/asaskevich/EventBus` | In-process pub/sub |
| Migration | `github.com/rubenv/sql-migrate` | DB schema versioning |
| ID Generation | `github.com/rs/xid` | Unique IDs |
| Password | `golang.org/x/crypto` | bcrypt hashing |
| Testing | `github.com/stretchr/testify` | Test assertions |
| Mocking | `github.com/vektra/mockery` | Interface mock generation |

### Frontend (Flutter)

| Purpose | Package | Notes |
|---------|---------|-------|
| State Management | `flutter_riverpod`, `riverpod_annotation` | Provider-based DI |
| HTTP Client | `dio` | Interceptors for auth |
| WebSocket | `web_socket_channel` | Real-time location |
| Map | `flutter_map` (v6+), `latlong2` | OpenStreetMap |
| Geolocation | `geolocator` | GPS tracking |
| Kanban | `appflowy_board` | Drag-drop task board |
| Charts | `fl_chart` | Dashboard analytics |
| Secure Storage | `flutter_secure_storage` | Token storage |
| File Picker | `file_picker` | Document upload |
| Bottom Nav | `awesome_bottom_bar` | Navigation |
| Calendar | `table_calendar` | Leave/attendance calendar |
| Date Picker | `date_picker_timeline` | Horizontal date strip |
| Image Picker | `image_picker` | Profile photos |
| Permissions | `permission_handler` | Runtime permissions |
| CSV/Excel | `csv`, `excel` | Report export |
| Network Image | `cached_network_image` | Image caching |
| Utils | `intl`, `uuid`, `logger`, `freezed_annotation`, `json_annotation` | Formatting, IDs, logging, immutability |

### Recommended UI/UX Packages (Mobile-First)

| Purpose | Package | Why |
|---------|---------|-----|
| Animations | `flutter_animate` | Declarative animations for page transitions, list items |
| Shimmer Loading | `shimmer` | Skeleton loading placeholders |
| Pull to Refresh | `pull_to_refresh` or `refreshed` | Better pull-to-refresh than built-in |
| Toast/Snack | `fluttertoast` or `toastification` | Better feedback than SnackBar |
| Dialogs | `flutter_smart_dialog` | Non-blocking, queueable dialogs |
| Responsive | `responsive_framework` | Auto-adapt to phone/tablet/desktop |
| Lottie | `lottie` | JSON animations for empty states, success |
| Blur | `flutter_blurhash` or `image` | Image blur placeholders |
| Skeleton | `skeletonizer` | Auto skeleton from existing widgets |
| Swipe | `flutter_slidable` | Swipe-to-delete/edit on list items |
| Staggered Grid | `flutter_staggered_grid_view` | Pinterest-style layouts |
| Intro | `introduction_screen` | Onboarding screens |
| Badges | `badges` | Notification badges on icons |
| Empty States | `empty_widget` or custom | Better "no data" screens |
| Transitions | `page_transition` | Smooth page animations |
| Form Validation | `formz` or `reactive_forms` | Type-safe form validation |
| Search | `flutter_typeahead` | Autocomplete search fields |
| Image Cropping | `image_cropper` | Profile photo editing |
| Loading | `loading_animation_widget` | Custom loading indicators |
| Bottom Sheets | `modal_bottom_sheet` | iOS-style draggable sheets |
| Charts Enhanced | `syncfusion_flutter_charts` (free) | Advanced charts if fl_chart insufficient |
| Confetti | `confetti` | Celebration animations for achievements |
| Ripple | `simple_ripple_animation` | Already used for punch button |
| Smooth Indicator | `smooth_page_indicator` | Already used for onboarding |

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

| Service | Purpose |
|---------|---------|
| PostgreSQL | Primary database |
| Redis | MQ broker + WebSocket Pub/Sub + caching |

---

## 🚫 Boilerplate Features NOT Used

These exist in Improwised/golang-api but are **NOT** included in EmployeePro:

| Feature | Why Removed |
|---------|-------------|
| Ory Kratos | Using built-in JWT auth (`pkg/jwt`) instead |
| Flipt (feature flags) | Not needed for initial scope |
| Sentry monitoring | Can add later if needed |
| Prometheus metrics | Can add later if needed |
| SMTP helper | Will add dedicated notification service later |
| MySQL/SQLite dialects | PostgreSQL only (`DB_DIALECT=postgres`) |
| Google Cloud Pub/Sub | Redis-only MQ backend |
| Kafka/RabbitMQ | Redis-only MQ backend |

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
9. **Error handling**: Show `SnackBar` on failures, provide retry buttons
10. **Mobile-first UI**:
    - Minimum touch target: 48x48dp
    - Use `SingleChildScrollView` to prevent overflow
    - `SafeArea` for all screens
    - Responsive: test on 360px width minimum
    - Dark mode support on all screens
11. **Loading states**: Show `CircularProgressIndicator` or shimmer, never blank
12. **Empty states**: Show friendly message + action when lists are empty
13. **Form validation**: Validate before API calls, show field-level errors
14. **Navigation**: Use named routes or push with proper context
15. **No private method access across classes**: Don't call `_privateMethod()` from outside the class

### General
16. **No comments unless asked**: Keep code clean and self-documenting
17. **Follow existing conventions**: Match naming, formatting, and patterns in the codebase
18. **Build before done**: Always verify `flutter analyze` and `flutter build web` pass
19. **No new dependencies without justification**: Check if existing packages can solve the problem
20. **Security first**: Never log tokens, passwords, or PII. Use secure storage for secrets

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
| Industry | Shifts | Work Days | Hours/Day | Key Departments |
|----------|--------|-----------|-----------|-----------------|
| IT | General (9-6) | 5 | 8 | Engineering, Product, Design, QA, DevOps |
| Manufacturing | Morning/Evening/Night | 6 | 8 | Production, QC, Maintenance, Warehouse |
| Healthcare | Day/Night (12h) | 5 | 12 | Medical, Nursing, Pharmacy, Lab |
| Retail | Opening/Closing | 6 | 8 | Sales, Inventory, Customer Service |
| Construction | Day Shift (7-5) | 6 | 10 | Site, Engineering, Safety, Procurement |
| Education | School Hours | 5 | 8 | Academic, Admin, Library, Sports |
| Hospitality | Morning/Afternoon/Night | 6 | 8 | Front Desk, Housekeeping, F&B, Kitchen |
| Logistics | Day/Night (12h) | 6 | 12 | Operations, Fleet, Warehouse, Dispatch |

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

| Feature | Backend | Flutter | Tests | Status |
|---------|---------|---------|-------|--------|
| Multi-company | ✅ | ✅ | ✅ | Complete |
| Company switcher | ✅ | ✅ | ✅ | Complete |
| Bulk employee import | ✅ | ✅ | ✅ | Complete |
| Password reset | ✅ | — | ✅ | Backend done |
| Shift management | ✅ | ✅ | ✅ | Complete |
| Overtime tracking | ✅ | ✅ | ✅ | Complete |
| Branch management | ✅ | ✅ | ✅ | Complete |
| Org chart | ✅ | ✅ | ✅ | Complete |
| Calendar events | ✅ | ✅ | — | Complete |
| Reminders | ✅ | — | — | Backend done |
| Project tracking | ✅ | — | — | Backend done |
| Reports | ✅ | ✅ | — | Complete |
| Leave type CRUD | ✅ | ✅ | — | Complete |
| Industry onboarding | ✅ | ✅ | — | Complete |
| Role-based dashboards | ✅ | ✅ | — | Complete |
| Location tracking | ✅ | — | — | Backend done |
| WebSocket real-time | — | — | — | Not started |
| Email notifications | — | — | — | Not started |
| File uploads | — | — | — | Not started |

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

*Compiled from TODO.md, PROJECT_CURRENT_STATE.md, README.md + Improwised/golang-api source*
*Last Updated: 2026-04-04*
