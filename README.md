# EmployeePro

> **Open-source, self-hosted, multi-company Employee Management System (ERP)** — built for every industry, from 15-person startups to 1500+ enterprises.

[![Go](https://img.shields.io/badge/Go-1.21+-00ADD8?logo=go)](https://go.dev/)
[![Flutter](https://img.shields.io/badge/Flutter-3.24+-02569B?logo=flutter)](https://flutter.dev/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-336791?logo=postgresql)](https://www.postgresql.org/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

---

## 🎯 Overview

EmployeePro is a **production-grade, open-source ERP** for workforce management. It is **industry-agnostic** — pre-configured defaults for IT, Manufacturing, Healthcare, Retail, Construction, Education, Hospitality, and Logistics. Any user can create unlimited companies, each with full data isolation, RBAC, and customizable settings.

### Key Features

| Feature | Description |
|---------|-------------|
| **Multi-Company** | Unlimited companies, strict data isolation, company switcher |
| **Bulk Employee Import** | CSV/Excel upload with preview, validation, auto-generated passwords |
| **Attendance Tracking** | Punch in/out, daily summaries, company-scoped |
| **Shift Management** | Configurable shifts (morning/evening/night/rotating) per industry |
| **Leave Management** | Custom leave types, balances, approval workflows |
| **Overtime Tracking** | Request/approve/reject with rate multipliers |
| **Task Management** | CRUD, status tracking, time logging, project-scoped |
| **Project Tracking** | Projects, members, task association |
| **Payroll** | Ledger entries, approval, reversal |
| **Location Tracking** | GPS ping, real-time WebSocket streaming, geofencing, background service |
| **Company Calendar** | Events, holidays, birthdays, leave overlays |
| **Reminders** | Scheduled notifications per user |
| **Org Chart** | Hierarchical departments/divisions/teams |
| **Reports** | Company summary, attendance, leave, payroll |
| **Branch Management** | Multi-location support with geofencing |
| **Password Reset** | Token-based secure password recovery |
| **Role-Based Dashboards** | Admin, Manager, Employee — each with tailored UI |
| **Industry Onboarding** | 4-step wizard auto-configures shifts, departments, policies |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Flutter Frontend                      │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌────────────┐ │
│  │ Admin    │ │ Manager  │ │ Employee │ │ Onboarding │ │
│  │ Dashboard│ │ Dashboard│ │ Dashboard│ │ Wizard     │ │
│  └──────────┘ └──────────┘ └──────────┘ └────────────┘ │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌────────────┐ │
│  │ Calendar │ │ Reports  │ │ Settings │ │ Overtime   │ │
│  └──────────┘ └──────────┘ └──────────┘ └────────────┘ │
└─────────────────────────────────────────────────────────┘
                          │
                    REST API (JWT)
                          │
┌─────────────────────────────────────────────────────────┐
│                     Go Fiber Backend                     │
│  ┌─────────┐ ┌──────────┐ ┌──────────┐ ┌─────────────┐ │
│  │ Auth    │ │ Company  │ │ Employee │ │ Attendance  │ │
│  └─────────┘ └──────────┘ └──────────┘ └─────────────┘ │
│  ┌─────────┐ ┌──────────┐ ┌──────────┐ ┌─────────────┐ │
│  │ Leave   │ │ Payroll  │ │ Tasks    │ │ Location    │ │
│  └─────────┘ └──────────┘ └──────────┘ └─────────────┘ │
│  ┌─────────┐ ┌──────────┐ ┌──────────┐ ┌─────────────┐ │
│  │ Calendar│ │ Reports  │ │ Projects │ │ Settings    │ │
│  └─────────┘ └──────────┘ └──────────┘ └─────────────┘ │
│  ┌─────────────────────────────────────────────────────┐│
│  │  Graceful Shutdown │ Error Handling │ RBAC Middleware││
│  └─────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────┘
              │                    │
        ┌─────┴─────┐        ┌─────┴─────┐
        │ PostgreSQL│        │   Redis   │
        │ (Prod)    │        │ (Pub/Sub) │
        └───────────┘        └───────────┘
        ┌───────────┐
        │  SQLite   │
        │  (Tests)  │
        └───────────┘
```

---

## 🚀 Quick Start

### Backend

```bash
cd backend
cp .env.example .env
# Edit .env with your database credentials
make migrate-up
go run main.go api
```

### Frontend

```bash
cd frontend
flutter pub get
flutter run
```

---

## 📁 Project Structure

```
ems-flutter/
├── backend/                      # Go Fiber API
│   ├── cli/                      # Cobra CLI commands
│   ├── config/                   # Environment configuration
│   ├── constants/                # App constants
│   ├── controllers/api/v1/       # HTTP handlers (WebSocket support)
│   ├── database/migrations/      # SQL migrations
│   ├── middlewares/              # Auth, RBAC, error handling
│   ├── models/                   # Data models + DB queries
│   ├── pkg/                      # Shared packages (jwt, errors, events)
│   ├── routes/                   # Route registration
│   ├── services/                 # Business logic (GeofenceService, WebSocketManager)
│   ├── testutil/                 # Test helpers (SQLite)
│   ├── utils/                    # Utilities
│   └── API_DOCUMENTATION.md      # Complete API docs
├── frontend/                     # Flutter application
│   └── lib/
│       ├── core/
│       │   ├── api/              # API client, endpoints
│       │   ├── theme/            # Material 3 design system
│       │   ├── widgets/          # Reusable UI components (7 widgets)
│       │   ├── errors/           # Typed error classes
│       │   ├── services/         # ErrorHandler, utilities
│       │   └── core.dart         # Barrel export
│       ├── features/
│       │   ├── admin/            # Admin dashboard
│       │   ├── auth/             # Login, registration
│       │   ├── attendance/       # Attendance tracking
│       │   ├── calendar/         # Company calendar
│       │   ├── company/          # Company selection/switcher
│       │   ├── dashboard/        # Role-based routing
│       │   ├── employee_import/  # Bulk CSV/Excel import
│       │   ├── leave/            # Leave management
│       │   ├── location/         # Real-time GPS + WebSocket
│       │   ├── manager/          # Manager dashboard
│       │   ├── onboarding/       # Industry setup wizard
│       │   ├── org_chart/        # Org visualization
│       │   ├── overtime/         # Overtime tracking
│       │   ├── payroll/          # Payroll ledger
│       │   ├── reports/          # Reports & analytics
│       │   ├── settings/         # Company settings
│       │   └── tasks/            # Task management
│       └── main.dart             # ErrorBoundary → AuthGate → CompanyGate → Dashboard
├── PROJECT_CURRENT_STATE.md      # Detailed architecture & state
├── TODO.md                        # Task tracking
└── .opencode/AGENTS.md           # Development instructions
```

---

## 🧪 Testing

### Backend (TDD)

```bash
cd backend
go test ./... -v -count=1
```

All tests use **SQLite in-memory** (pure-Go, no CGO). Production uses **PostgreSQL**.

| Package | Tests | Status |
|---------|-------|--------|
| `models/` | 34+ | ✅ Pass |
| `services/` | 30+ (incl. Geofence, WebSocket) | ✅ Pass |
| `pkg/jwt/` | 7 | ✅ Pass |
| `middlewares/` | 6 | ✅ Pass |
| `utils/` | 4 | ✅ Pass |
| **Total** | **80+** | ✅ **All Pass** |

### Frontend

```bash
cd frontend
flutter analyze
flutter test
```

---

## 🏭 Supported Industries

| Industry | Default Shifts | Departments | Work Days | Hours/Day |
|----------|---------------|-------------|-----------|-----------|
| IT | General (9-6) | Engineering, Product, Design, QA, DevOps | 5 | 8 |
| Manufacturing | Morning/Evening/Night | Production, QC, Maintenance, Warehouse | 6 | 8 |
| Healthcare | Day/Night (12h) | Medical, Nursing, Pharmacy, Lab | 5 | 12 |
| Retail | Opening/Closing | Sales, Inventory, Customer Service | 6 | 8 |
| Construction | Day Shift (7-5) | Site, Engineering, Safety, Procurement | 6 | 10 |
| Education | School Hours | Academic, Admin, Library, Sports | 5 | 8 |
| Hospitality | Morning/Afternoon/Night | Front Desk, Housekeeping, F&B, Kitchen | 6 | 8 |
| Logistics | Day/Night (12h) | Operations, Fleet, Warehouse, Dispatch | 6 | 12 |

---

## 🔐 RBAC Matrix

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

---

## 📄 License

MIT License. See [LICENSE](LICENSE) for details.
