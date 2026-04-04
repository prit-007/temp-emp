# EMS Flutter Project: Current State Architecture

Last Updated: 2026-04-04
Project Root: D:\Github_Repos\ems-flutter
Package Name: emp_manage_system
App Display Name: EmployeePro

---

## 1. Project Summary

EmployeePro is a **production-grade, open-source, multi-company ERP** for workforce management. It is industry-agnostic with pre-configured defaults for 8 industries (IT, Manufacturing, Healthcare, Retail, Construction, Education, Hospitality, Logistics). The system supports companies from 15 to 1500+ employees with full data isolation, RBAC, and customizable settings.

**Current State:** Backend is production-ready with 80+ passing TDD tests. Flutter frontend has complete role-based dashboards, company management, calendar, reports, overtime tracking, org chart, and onboarding wizard. Legacy prototype screens still exist in `lib/screens/` but are not routed.

---

## 2. Architecture

### 2.1 Backend (Go Fiber)
- **Framework:** Go Fiber v2 with Cobra CLI
- **Database:** PostgreSQL (production), SQLite in-memory (tests via `modernc.org/sqlite`)
- **Query Builder:** goqu v9
- **Auth:** JWT with company_id + role claims
- **Message Queue:** Watermill + Redis Pub/Sub
- **Error Handling:** Custom typed errors with panic recovery middleware
- **Graceful Shutdown:** HTTP → Redis → DB → Watermill (15s timeout)

### 2.2 Frontend (Flutter)
- **State Management:** Riverpod
- **HTTP Client:** Dio with JWT interceptor
- **Architecture:** Feature-first (data/domain/presentation)
- **Routing:** AuthGate → CompanyGate → RoleBasedDashboard
- **Storage:** FlutterSecureStorage for JWT + company context

---

## 3. Backend Structure

```
backend/
├── cli/api.go                    # Server startup + graceful shutdown
├── config/                       # Environment configuration
├── constants/                    # App constants, roles, error messages
├── controllers/api/v1/           # 12 controllers (auth, company, attendance, leave, payroll, tasks, location, calendar, reports, projects, employee_import, company_settings, password_reset)
├── database/migrations/          # 5 migration files
├── middlewares/                  # Authenticated, RBAC, error handler, panic recovery, logging
├── models/                       # 12 models (user, company, attendance, task, leave, payroll, location, calendar, reports, project, company_settings, password_reset)
├── pkg/
│   ├── errors/                   # Typed error codes + helpers
│   ├── events/                   # Event bus
│   ├── jwt/                      # JWT create/parse with company_id + role
│   ├── structs/                  # Request/response structs
│   └── watermill/                # Redis publisher
├── routes/main.go                # All routes with RBAC middleware
├── services/                     # 10 services with business logic
├── testutil/                     # SQLite test DB + fixtures
├── utils/                        # Password hashing, validation helpers
├── API_DOCUMENTATION.md          # Complete API docs
├── .env.example                  # Environment template
├── .env.testing                  # SQLite test config
└── Makefile                      # Migration commands
```

---

## 4. Frontend Structure

```
frontend/lib/
├── core/
│   ├── api/api_client.dart       # Dio client with JWT interceptor
│   ├── api/endpoints.dart        # All API endpoints
│   └── theme/app_theme.dart      # Light/dark themes
├── features/
│   ├── admin/                    # Admin dashboard (9-card grid, stats, activity)
│   ├── auth/                     # Login, registration, auth provider
│   ├── attendance/               # Attendance tracking
│   ├── calendar/                 # Company calendar with events
│   ├── company/                  # Company selection, switcher, creation
│   ├── dashboard/                # Role-based routing (Admin/Manager/Employee)
│   ├── employee_import/          # Bulk CSV/Excel import
│   ├── leave/                    # Leave management + type management
│   ├── location/                 # GPS tracking
│   ├── manager/                  # Manager dashboard
│   ├── onboarding/               # 4-step industry setup wizard
│   ├── org_chart/                # Hierarchical org visualization
│   ├── overtime/                 # Overtime tracking + approvals
│   ├── payroll/                  # Payroll ledger
│   ├── reports/                  # Reports (summary, attendance, leave, payroll)
│   ├── settings/                 # Company settings (5 tabs)
│   └── tasks/                    # Task management
├── screens/                      # LEGACY — not routed, to be removed
└── main.dart                     # AuthGate → CompanyGate → RoleBasedDashboard
```

---

## 5. Database Schema

### Core Tables
- `employees` — Users with company_id, branch_id, shift_id, employee_code, dob, gender, emergency_contact, employment_type, hourly_rate
- `companies` — Multi-tenant companies with slug, owner_id, status, settings (JSONB)
- `company_members` — Employee-company membership with role, status, joined_at

### Business Tables (all company-scoped)
- `attendance_events`, `attendance_summaries`
- `leave_types`, `leave_requests`, `leave_balances`
- `tasks` (with project_id)
- `payroll_ledger`, `payroll_rules`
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

---

## 6. API Endpoints

| Category | Endpoints | Auth | RBAC |
|----------|-----------|------|------|
| **Auth** | POST /login, /register, /select-company | Mixed | — |
| **Company** | GET/POST /companies, /companies/my, /companies/:id/members | ✅ | Admin for write |
| **Employee Import** | GET /template, POST /preview, /execute | ✅ | Admin |
| **Attendance** | POST /punch-in, /punch-out, GET /summary | ✅ | Company required |
| **Leave** | GET/POST /leaves/types, /request, /my-requests, /balances, /cancel, /pending, /approve, /reject | ✅ | Manager for approve |
| **Tasks** | GET/POST/PATCH/DELETE /tasks, /tasks/my, /tasks/team, /tasks/:id/time | ✅ | Manager for team |
| **Payroll** | GET/POST /payroll/ledger, /approve, /reverse | ✅ | Admin for write |
| **Location** | POST /location/ping, GET /location/my, /active, /history/:id | ✅ | Company required |
| **Calendar** | GET/POST/PATCH/DELETE /calendar/events, /reminders | ✅ | Admin for write |
| **Reports** | GET /reports/summary, /attendance, /leave, /payroll | ✅ | Admin |
| **Projects** | GET/POST/PATCH/DELETE /projects, /projects/:id/members | ✅ | Admin for write |
| **Settings** | GET/PATCH /settings, /shifts, /branches, /org/tree, /overtime | ✅ | Admin for write |
| **Password** | POST /password/reset/request, /reset/confirm | ❌ | — |

---

## 7. Test Coverage

| Package | Tests | Status |
|---------|-------|--------|
| `models/` | 34+ | ✅ All pass |
| `services/` | 30+ | ✅ All pass |
| `pkg/jwt/` | 7 | ✅ All pass |
| `middlewares/` | 6 | ✅ All pass |
| `utils/` | 4 | ✅ All pass |
| **Total** | **80+** | ✅ **All pass** |

**Test Strategy:** SQLite in-memory (pure-Go, no CGO) for tests. PostgreSQL for production. Full schema in `testutil/testdb.go`. Fixtures for owner, admin, manager, employee, company.

---

## 8. Industry Defaults

| Industry | Shifts | Departments | Work Days | Hours/Day |
|----------|--------|-------------|-----------|-----------|
| IT | General (9-6) | Engineering, Product, Design, QA, DevOps, HR, Finance | 5 | 8 |
| Manufacturing | Morning/Evening/Night | Production, QC, Maintenance, Warehouse, Safety, HR, Finance | 6 | 8 |
| Healthcare | Day/Night (12h) | Medical, Nursing, Pharmacy, Lab, Admin, Finance | 5 | 12 |
| Retail | Opening/Closing | Sales, Inventory, Customer Service, Cashier, Management, HR | 6 | 8 |
| Construction | Day Shift (7-5) | Site, Engineering, Safety, Procurement, Admin, Finance | 6 | 10 |
| Education | School Hours | Academic, Admin, Library, Sports, Finance, HR | 5 | 8 |
| Hospitality | Morning/Afternoon/Night | Front Desk, Housekeeping, F&B, Kitchen, Management, HR, Finance | 6 | 8 |
| Logistics | Day/Night (12h) | Operations, Fleet, Warehouse, Dispatch, Admin, Finance | 6 | 12 |

---

## 9. Known Issues & Technical Debt

1. **Legacy screens** — `lib/screens/` contains prototype UI not migrated to feature-first architecture
2. **Legacy tests** — `leave_models_test.dart` and `task_model_test.dart` have type mismatches
3. **Firebase** — Still in pubspec.yaml but unused (should be removed)
4. **WebSocket** — Not yet implemented for real-time location
5. **Email** — Password reset returns token in response (no email sending yet)
6. **No integration tests** — Only unit tests exist for backend
7. **No Flutter tests** — Widget/integration tests not yet written

---

## 10. Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `IS_DEVELOPMENT` | Dev mode | true |
| `APP_PORT` | Server port | 127.0.0.1:3000 |
| `DB_DIALECT` | postgres or sqlite3 | postgres |
| `DB_HOST/PORT/USERNAME/PASSWORD/NAME` | PostgreSQL connection | — |
| `JWT_SECRET` | JWT signing key | — |
| `REDIS_HOST` | Redis connection | localhost:6379 |
| `DEFAULT_COMPANY_ID` | Auto-select company | — |
| `ALLOW_AUTO_CREATE_COMPANY` | Auto-create on first login | true |

---

## 11. Build & Run

### Backend
```bash
cd backend
cp .env.example .env
make migrate-up          # Run migrations
go run main.go api       # Start server
```

### Frontend
```bash
cd frontend
flutter pub get
flutter run              # Run on connected device
flutter analyze          # Check for errors
flutter build web        # Build for web
```

### Tests
```bash
cd backend
go test ./... -v -count=1   # All tests
go test ./models/... -v     # Model tests only
go test ./services/... -v   # Service tests only
```
