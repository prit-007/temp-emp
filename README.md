# EmployeePro

<div align="center">

> **Open-source, self-hosted, multi-company Employee Management System (ERP)** — built for every industry, from 15-person startups to 1500+ enterprises.

[![Go](https://img.shields.io/badge/Go-1.21+-00ADD8?logo=go)](https://go.dev/)
[![Flutter](https://img.shields.io/badge/Flutter-3.24+-02569B?logo=flutter)](https://flutter.dev/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-336791?logo=postgresql)](https://www.postgresql.org/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Stars](https://img.shields.io/github/stars/prit-007/ems-flutter?style=social)](https://github.com/prit-007/ems-flutter/stargazers)

[🚀 Quick Start](#-quick-start) • [📖 Features](#-key-features) • [🏗️ Architecture](#-architecture) • [💻 Contribute](#-join-our-community)

</div>

---

## 🦸 Hero — Why EmployeePro Exists

Every growing organization faces the same pain: **managing people shouldn't cost a fortune.**

Commercial ERPs like Workday, SAP SuccessFactors, or Oracle HCM cost **$50-200+ per employee/month**. For a 500-person company, that's **$30,000-$120,000 annually** — just for basic attendance and leave tracking. Most startups and SMBs don't have that budget, so they resort to spreadsheets, broken Google Forms, or expensive SaaS that locks them in.

**EmployeePro changes that.**

> **Our Vision:** Democratize enterprise-grade workforce management — make it free, open, and accessible to every organization, anywhere.

We built EmployeePro to solve real problems:
- ⛔ **No more expensive per-seat pricing** — unlimited employees, unlimited companies, one flat open-source project
- 🔒 **Your data stays yours** — self-host on your own infrastructure, no vendor lock-in
- 🌍 **Built for real industries** — pre-configured for IT, Manufacturing, Healthcare, Retail, Construction, Education, Hospitality, and Logistics
- 🚀 **Production-ready** — 80+ tests, RBAC, real-time GPS tracking, WebSocket streaming, complete payroll ledger

---

## ✨ Why Choose EmployeePro?

| Feature | EmployeePro | Commercial ERPs |
|---------|-------------|-----------------|
| **Cost** | 🆓 Free forever | $50-200+ /employee/month |
| **Deployment** |🏠 Self-host anywhere | Cloud-only usually |
| **Data Ownership** |🔐 100% yours | Vendor locked |
| **Companies** |∞ Unlimited | 1-10 typically |
| **Customization** |🎨 Full source access | Limited APIs |
| **Industry Templates** |🛠️ 8 built-in | Often add-on |
| **Setup Time** |⚡ Hours | Weeks/months |
| **Support** |🌐 Community driven | Expensive support tiers |

---

## 🎯 Who Is This For?

EmployeePro is built for **every organization** that needs to manage people:

- **🏢 Startups (15-50 employees)** — Skip the $5K/yearSaaS bills, get professional HR tools free
- **🏭 SMEs (50-500 employees)** — Outgrow spreadsheets, automate attendance, leave, and payroll
- **🏢 Enterprises (500-1500+)** — Replace expensive legacy systems, multi-company support with data isolation
- **🏗️ Agencies & Consulting Firms** — Track time, tasks, and billable hours across projects
- **🏭 Manufacturing & Logistics** — Shift management, GPS tracking, overtime compliance
- **🏥 Healthcare** — 12-hour shift support, compliance tracking
- **🏫 Educational Institutions** — Faculty management, attendance
- **🏨 Hospitality** — Multi-shift scheduling, rotating teams

---

## 🛠️ Technology Stack — Why We Built It This Way

| Layer | Technology | Why We Chose It |
|-------|------------|----------------|
| **Backend** | Go + Fiber | High concurrency, compiled binaries, simple deployment |
| **Database** | PostgreSQL | ACID compliance, JSON support, reliable |
| **Cache/Pub-Sub** | Redis (via Watermill) | Real-time features, message queue, session management |
| **Query Builder** | goqu | Type-safe SQL building, no ORM overhead |
| **Frontend** | Flutter | Single codebase, iOS + Android + Web + Desktop |
| **Auth** | JWT (with company_id claim) | Stateless, multi-company context, industry standard |
| **Testing** | SQLite in-memory (modernc.org/sqlite) | Fast tests, no CGO required |
| **Container** | Podman | Docker-compatible, drop-in replacement |

**Go + Fiber** gives us **sub-millisecond response times** and **efficient WebSocket handling** for real-time GPS tracking. **goqu** provides type-safe SQL queries without GORM overhead. **Watermill** with Redis Pub/Sub enables reliable message queue for async processing. **Flutter** lets us deliver a **native-quality mobile experience** on all platforms from one codebase. **PostgreSQL** ensures **data integrity** for payroll and compliance.

---

## 🚀 Quick Start

### TL;DR

```bash
# 1. Start backend
cd backend
cp .env.example .env
# ⚙️ Edit .env with your database credentials
make migrate-up
go run main.go api

# 2. Start frontend
cd frontend
flutter pub get
flutter run
```

> 💡 **New to Go or Flutter?** No problem! Here's what each step does:

#### Step 1: Backend Setup

```bash
cd backend                    # Enter the backend folder
cp .env.example .env          # Copy the example config file
# 📝 Edit .env with your database credentials (DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME)
make migrate-up               # 🗄️ Create database tables automatically
go run main.go api           # ▶️ Start the API server (runs on http://localhost:8080)
```

**What this does:**
- `make migrate-up` runs all SQL migrations to set up tables
- `go run main.go api` starts the REST API with JWT authentication

#### Step 2: Frontend Setup

```bash
cd frontend                   # Enter the frontend folder
flutter pub get             # 📦 Download all dependencies
flutter run                 # 🚀 Launch the app (opens in emulator/simulator)
```

> 💻 **Need Flutter?** Download from [flutter.dev](https://flutter.dev/docs/get-started/install)

---

## 📖 Key Features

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
│  └────��─────┘ └──────────┘ └──────────┘ └────────────┘ │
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

## 🧪 Testing

### Backend (TDD)

```bash
cd backend
go test ./... -v -count=1
```

All tests use **SQLite in-memory** via `modernc.org/sqlite` (pure-Go, no CGO required). Production uses **PostgreSQL**.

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

## 📊 Feature Matrix

| Feature | Status |
|---------|--------|
| Multi-Company | ✅ Complete |
| Bulk Employee Import | ✅ Complete |
| Attendance Tracking | ✅ Complete |
| Shift Management | ✅ Complete |
| Leave Management | ✅ Complete |
| Overtime Tracking | ✅ Complete |
| Task Management | ✅ Complete |
| Project Tracking | ✅ Complete |
| Payroll Ledger | ✅ Complete |
| GPS Location Tracking | ✅ Complete |
| Company Calendar | ✅ Complete |
| Org Chart | ✅ Complete |
| Reports | ✅ Complete |
| Branch Management | ✅ Complete |
| Industry Onboarding | ✅ Complete |
| Real-time Location (Phase 1) | ✅ Complete |
| UI/UX Redesign (Phase 2) | ✅ Complete |
| Push Notifications | 🔜 Not Started |
| Offline Mode | 🔜 Not Started |
| Multi-language (i18n) | 🔜 Not Started |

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

## 📁 Project Structure

```
ems-flutter/
├── backend/                      # Go Fiber API (Improwised/golang-api boilerplate)
│   ├── cli/                     # Cobra CLI commands (api, migrate, worker, dead-letter-queue)
│   ├── config/                  # envconfig-based configuration
│   ├── controllers/api/v1/     # HTTP handlers using JSend (clevergo.tech/jsend)
│   ├── database/migrations/    # SQL migrations
│   ├── middlewares/            # Auth, RBAC, error handling
│   ├── models/                  # Data models + goqu queries (XxxModel)
│   ├── pkg/                     # Shared packages (jwt, errors, watermill, events)
│   ├── routes/                  # Route registration (routes/main.go)
│   ├── services/                # Business logic (XxxService)
│   ├── testutil/               # SQLite in-memory test helpers
│   ├── utils/                   # Utilities
│   ├── app.go                   # Application bootstrap
│   ├── main.go                  # Entry point
│   ├── Makefile                 # Build targets
│   ├── Dockerfile              # Production image
│   ├── Dockerfile.dev           # Development image
│   ├── .air.toml               # Hot reload config
│   ├── .golangci.yaml          # Linter config
│   ├── .mockery.yaml           # Mock generation config
│   └── compose.yaml            # Podman compose (dev)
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
├── compose.yaml                 # Root Podman compose (orchestration)
├── compose.prod.yml           # Production compose
├── Makefile                    # Root-level targets
└── CONTRIBUTING.md             # Contribution guidelines
```

### Architecture Pattern (Strict Chain)

The backend follows a strict layered architecture:

```
models/XxxModel     →  Database queries using goqu
services/XxxService →  Business logic
controllers/api/v1/ →  HTTP handlers (JSend responses)
routes/main.go      →  Route registration
```

### Key Configuration Files

| File | Purpose |
|------|---------|
| `.air.toml` | Hot reload for Go development |
| `.golangci.yaml` | Linting configuration |
| `.mockery.yaml` | Auto-mock generation for interfaces |
| `compose.yaml` | Podman compose for dev environment |
| `compose.prod.yml` | Production orchestration |

---

## 🔭 What's Next? — Roadmap

We're just getting started! Here are upcoming features:

- [ ] 📱 **Mobile App Improvements** — Push notifications, offline mode
- [ ] 📊 **Advanced Analytics** — Custom dashboards, AI-powered insights
- [ ] 🔗 **Integrations** — Slack, Microsoft Teams, Zapier
- [ ] 🌐 **Multi-language Support** — i18n for global teams
- [ ] 📄 **Document Management** — Contracts, ID verification
- [ ] 💬 **Internal Chat** — Team communication
- [ ] 📅 **Advanced Scheduling** — Drag-drop shift planning
- [ ] 🔔 **Webhooks** — Event-driven integrations

Want to influence the roadmap? [Open an issue](https://github.com/prit-007/ems-flutter/issues) or join the discussion!

---

## 👋 Meet The Maintainer

Hey! I'm **Prit Vasani** — the creator and maintainer of EmployeePro.

I built this because I saw too many startups suffering with expensive, locked-down HR software. I wanted to give something back to the community.

**Let's connect:**

| Platform | Link |
|----------|------|
| 💼 **LinkedIn** | [prit-vasani-007](https://www.linkedin.com/in/prit-vasani-007/) |
| 📧 **Email** | [pritvasani2@gmail.com](mailto:pritvasani2@gmail.com) |
| 🐙 **GitHub** | [prit-007](https://github.com/prit-007) |

---

## 🤝 Join Our Community

EmployeePro is a community-driven project. We'd love for you to be part of it!

### Ways to Contribute

- ⭐ **Star the repo** — Show your support
- 🐛 **Report bugs** — Open an issue
- 💡 **Request features** — Share your ideas
- 📝 **Improve docs** — PRs welcome
- 🧑‍💻 **Write code** — Pick an issue
- 🗣️ **Spread the word** — Share with your network

Check out our [CONTRIBUTING.md](CONTRIBUTING.md) for detailed guidelines!

---

## 📄 License

MIT License. See [LICENSE](LICENSE) for details.

---

<div align="center">

**If this project helps you, please ⭐ star it and share it!**

Made with ❤️ by [Prit Vasani](https://github.com/prit-007)

</div>