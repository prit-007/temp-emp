# 🚀 EmployeePro

<div align="center">

![EmployeePro Banner](https://img.shields.io/badge/EmployeePro-Open--Source%20ERP-blue?style=for-the-badge&logo=rocket)

### The Open-Source, Self-Hosted Employee Management System (ERP)

**Built for every industry** — from 15-person startups to 1500+ enterprises

[![Go](https://img.shields.io/badge/Go-1.21+-00ADD8?logo=go&style=flat-square)](https://go.dev/)
[![Flutter](https://img.shields.io/badge/Flutter-3.24+-02569B?logo=flutter&style=flat-square)](https://flutter.dev/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-336791?logo=postgresql&style=flat-square)](https://www.postgresql.org/)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)
[![Tests](https://img.shields.io/badge/Tests-80%2B%20Passing-brightgreen?style=flat-square)]()
[![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20Android%20%7C%20Web%20%7C%20Desktop-blue?style=flat-square)]()

[🌐 Website](https://github.com/prit-007/ems-flutter) • [📖 Documentation](https://github.com/prit-007/ems-flutter#readme) • [💻 Contribute](CONTRIBUTING.md) • [🐛 Report Bug](https://github.com/prit-007/ems-flutter/issues)

</div>

---

## 🎯 The Mission

> ** democratize enterprise-grade workforce management — make it free, open, and accessible to every organization, anywhere.**

Every day, thousands of organizations struggle with expensive HR software that costs more than their coffee budget. We built **EmployeePro** to change that.

---

## 🏆 Why EmployeePro?

| What You Get | Commercial ERPs | EmployeePro |
|--------------|----------------|-------------|
| **Price Tag** | $50-200+/employee/month | 💰 **FREE Forever** |
| **Your Data** | Locked in their servers | 🔐 **You own 100%** |
| **Companies** | 1-10 limited | ∞ **Unlimited** |
| **Setup Time** | Weeks or months | ⚡ **Hours** |
| **Source Code** | Closed & proprietary | 🎨 **Fully customizable** |
| **Industries** | Usually one-size-fits-all | 🌍 **8 industries built-in** |

---

## 🎯 Who's It For?

```
┌─────────────────────────────────────────────────────────────────────┐
│  🏢 STARTUPS                    🏭 SMEs                    ⭐ YOU   │
│  15-50 employees               50-500 employees                  │
│  ─────────────────             ─────────────────                 │
│  • Skip $5K+/year SaaS          • Outgrow spreadsheets           │
│  • Professional HR tools        • Automate attendance            │
│  • Free from day one            • Complete payroll               │
│                                                                     │
│  🏭 MANUFACTURING              🏥 HEALTHCARE              🏨 HOSPITALITY │
│  • GPS tracking                • 12-hour shifts           • Multi-shift    │
│  • Shift management            • Compliance tracking       • Rotating teams │
│  • Overtime compliance         • Staff scheduling         • Scheduling    │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 🛠️ The Tech Stack (Why We Built It This Way)

| Layer | Technology | The "Why" |
|-------|------------|-----------|
| ⚡ **Backend** | Go + Fiber | Sub-millisecond responses, native WebSocket, single binary deployment |
| 🗄️ **Database** | PostgreSQL | ACID compliance, JSONB support, rock-solid reliability |
| 📡 **Real-time** | Redis + Watermill | Message queues, pub/sub, async processing |
| 🔧 **Query Builder** | goqu | Type-safe SQL, no ORM overhead, full control |
| 📱 **Frontend** | Flutter | One codebase → iOS, Android, Web, Desktop |
| 🔐 **Auth** | JWT | Stateless, scalable, company-scoped tokens |
| 🧪 **Testing** | SQLite (in-memory) | Fast tests, no CGO, pure Go |
| 📦 **Container** | Podman | Docker-compatible, rootless, secure |

---

## 🚀 Quick Start (5 Minutes)

```bash
# ─────────────────────────────────────────────────────────────────
# STEP 1: Get the Backend Running
# ─────────────────────────────────────────────────────────────────
cd backend
cp .env.example .env              # ← Edit with your DB credentials
make migrate-up                    # ← Creates all database tables
go run main.go api                 # ← API server on http://localhost:8080

# ─────────────────────────────────────────────────────────────────
# STEP 2: Get the Frontend Running
# ─────────────────────────────────────────────────────────────────
cd frontend
flutter pub get                    # ← Install dependencies
flutter run                        # ← Launch the app!
```

> 💡 **Don't have Go or Flutter?** [Get Go here](https://go.dev/dl/) | [Get Flutter here](https://flutter.dev/docs/get-started/install)

---

## 📦 What's Inside?

### Core Features (Production Ready ✅)

| Module | What It Does |
|--------|-------------|
| 🏢 **Multi-Company** | Unlimited companies with strict data isolation |
| 👥 **Employee Management** | Full CRUD, profiles, departments, org chart |
| 📥 **Bulk Import** | CSV/Excel upload with preview & validation |
| ⏰ **Attendance** | Punch in/out, daily summaries, geo-validation |
| 🕐 **Shifts** | Morning/Evening/Night, rotating shifts per industry |
| 🏖️ **Leave** | Custom types, balances, approval workflows |
| ⏳ **Overtime** | Request/approve with rate multipliers |
| ✅ **Tasks** | Kanban board, time logging, project-scoped |
| 💰 **Payroll** | Ledger entries, approval, reversal |
| 📍 **Location** | Real-time GPS, WebSocket streaming, geofencing |
| 📅 **Calendar** | Events, holidays, birthdays, leave overlays |
| 📊 **Reports** | Company summary, attendance, payroll reports |
| 🏬 **Branches** | Multi-location with geofencing |
| 🔐 **Security** | JWT auth, RBAC, password reset |

### Supported Industries (Pre-Configured)

| Industry | Shifts | Work Days | Departments |
|----------|--------|-----------|-------------|
| 🖥️ IT | 9-6, 5 days | Mon-Fri | Engineering, Product, Design, QA |
| 🏭 Manufacturing | Day/Eve/Night | Mon-Sat | Production, QC, Warehouse |
| 🏥 Healthcare | Day/Night (12h) | 5 days | Medical, Nursing, Pharmacy |
| 🛒 Retail | Opening/Closing | 6 days | Sales, Inventory, Support |
| 🏗️ Construction | Day (7-5) | Mon-Sat | Site, Engineering, Safety |
| 🏫 Education | School Hours | Mon-Fri | Academic, Admin, Library |
| 🏨 Hospitality | Morn/Aft/Night | 6 days | Front Desk, Housekeeping |
| 🚚 Logistics | Day/Night (12h) | 6 days | Operations, Fleet, Dispatch |

---

## 🏗️ The Architecture

```
┌────────────────────────────────────────────────────────────────────────┐
│                        FLUTTER FRONTEND                               │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌────────────┐  │
│  │  Admin   │ │ Manager  │ │ Employee │ │Onboarding│ │  Location  │  │
│  │Dashboard │ │Dashboard │ │Dashboard │ │ Wizard   │ │ + GPS      │  │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘ └────────────┘  │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌────────────┐  │
│  │ Calendar │ │ Reports  │ │ Settings │ │ Overtime │ │   Tasks    │  │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘ └────────────┘  │
└────────────────────────────────────────────────────────────────────────┘
                                    │
                           REST API (JWT)
                                    │
┌────────────────────────────────────────────────────────────────────────┐
│                         GO FIBER BACKEND                               │
│  ┌─────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────┐   │
│  │  Auth  │ │ Company  │ │Employee  │ │Attendance│ │  Location   │   │
│  └────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────────┘   │
│  ┌─────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────┐   │
│  │  Leave  │ │ Payroll  │ │  Tasks   │ │   Geo    │ │   WebSocket │   │
│  └────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────────┘   │
│  ┌─────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────┐   │
│  │Calendar │ │ Reports  │ │ Projects │ │ Settings │ │  Workers    │   │
│  └────────┘ └──────────┘ └──────────┘ └──────────┘ └──────────────┘   │
│                                                                        │
│  🔒 Graceful Shutdown  ⚡ Error Handling  🛡️ RBAC Middleware           │
└────────────────────────────────────────────────────────────────────────┘
                                    │
                 ┌──────────────────┴──────────────────┐
                 │                                         │
           ┌─────┴─────┐                           ┌─────┴─────┐
           │PostgreSQL│                           │  Redis   │
           │ Primary  │                           │Pub/Sub   │
           └──────────┘                           └──────────┘
           ┌──────────┐
           │ SQLite   │
           │ (Tests)  │
           └──────────┘
```

---

## 📊 The Game Plan (Roadmap)

```
┌─────────────────────────────────────────────────────────────────────┐
│                        🚀 DEVELOPMENT PHASES                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ✅ PHASE 1: Foundation (Complete)                                 │
│  ────────────────────────────────────────────                       │
│  • Multi-company architecture                                       │
│  • Employee management & import                                     │
│  • Attendance & shift management                                   │
│  • Leave & overtime tracking                                        │
│  • Task & project management                                        │
│  • Payroll ledger                                                  │
│  • Basic reports                                                   │
│                                                                     │
│  ✅ PHASE 2: Real-Time Location (Complete)                          │
│  ────────────────────────────────────────────                       │
│  • GPS tracking with background service                            │
│  • Geofence validation (Haversine algorithm)                       │
│  • WebSocket real-time streaming                                   │
│  • Work-from-home detection                                        │
│  • 80+ backend tests passing                                       │
│                                                                     │
│  ✅ PHASE 3: UI/UX Revolution (Complete)                            │
│  ────────────────────────────────────────────                       │
│  • Material 3 design system                                        │
│  • 7 reusable UI components                                        │
│  • Skeleton loaders                                                │
│  • Global error handling                                           │
│  • Page animations                                                 │
│                                                                     │
│  🔜 PHASE 3: Enhanced Features (In Progress)                      │
│  ────────────────────────────────────────────                       │
│  ✅ Email Notifications (SMTP)                                     │
│  📱 Push Notifications                                              │
│  📴 Offline mode with Drift                                        │
│  🌐 Multi-language support (i18n)                                  │
│                                                                     │
│  🔜 PHASE 4: X-Factor Modules (Upcoming)                          │
│  ────────────────────────────────────────────                       │
│  📊 Advanced analytics & AI insights                                │
│  💬 Internal team chat                                              │
│  📄 Document management                                            │
│  🔗 Webhooks & integrations                                       │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 🔐 Role-Based Access Control

```
┌────────────────────────────────────────────────────────────────┐
│                     PERMISSIONS MATRIX                         │
├──────────────┬──────────┬──────────┬──────────┬───────────────┤
│   Feature    │ Employee │ Manager  │  Admin   │    Owner     │
├──────────────┼──────────┼──────────┼──────────┼───────────────┤
│ Punch In/Out│    ✅    │    ✅    │    ✅    │      ✅       │
├──────────────┼──────────┼──────────┼──────────┼───────────────┤
│ My Tasks     │    ✅    │    ✅    │    ✅    │      ✅       │
├──────────────┼──────────┼──────────┼──────────┼───────────────┤
│ Apply Leave  │    ✅    │    ✅    │    ✅    │      ✅       │
├──────────────┼──────────┼──────────┼──────────┼───────────────┤
│ Approve Leave│    ❌    │    ✅    │    ✅    │      ✅       │
├──────────────┼──────────┼──────────┼──────────┼───────────────┤
│ Team Tasks   │    ❌    │    ✅    │    ✅    │      ✅       │
├──────────────┼──────────┼──────────┼──────────┼───────────────┤
│ Bulk Import │    ❌    │    ❌    │    ✅    │      ✅       │
├──────────────┼──────────┼──────────┼──────────┼───────────────┤
│ Payroll     │    ❌    │    ❌    │    ✅    │      ✅       │
├──────────────┼──────────┼──────────┼──────────┼───────────────┤
│ Reports     │    ❌    │    ❌    │    ✅    │      ✅       │
├──────────────┼──────────┼──────────┼──────────┼───────────────┤
│ Company Set │    ❌    │    ❌    │    ✅    │      ✅       │
└──────────────┴──────────┴──────────┴──────────┴───────────────┘
```

---

## 🧪 Testing

```bash
# Backend - 80+ tests passing
cd backend && go test ./... -v -count=1

# Frontend - Analysis & Tests
cd frontend && flutter analyze && flutter test
```

| Package | Tests | Status |
|---------|-------|--------|
| `models/` | 34+ | ✅ |
| `services/` | 30+ | ✅ |
| `pkg/jwt/` | 7 | ✅ |
| `middlewares/` | 6 | ✅ |
| `utils/` | 4 | ✅ |
| **Total** | **80+** | ✅ **ALL PASS** |

---

## 📂 Project Structure

```
ems-flutter/
├── 🟦 backend/                      # Go Fiber API
│   ├── cli/                        # Cobra commands (api, migrate, worker)
│   ├── config/                     # Environment config
│   ├── controllers/api/v1/        # HTTP handlers
│   ├── database/migrations/       # SQL migrations (6 files)
│   ├── middlewares/                # Auth, RBAC, error handling
│   ├── models/                     # goqu database models
│   ├── pkg/                        # Shared packages (jwt, errors, events)
│   ├── routes/                     # Route registration
│   ├── services/                   # Business logic
│   ├── testutil/                   # SQLite test helpers
│   ├── app.go                      # Bootstrap
│   ├── Makefile                    # Build targets
│   ├── Dockerfile                  # Production image
│   └── .air.toml                   # Hot reload
│
├── 🟩 frontend/                     # Flutter Application
│   ├── lib/
│   │   ├── core/                   # API, theme, widgets, errors
│   │   ├── features/               # All feature modules
│   │   │   ├── admin/              # Admin dashboard
│   │   │   ├── auth/               # Login, register
│   │   │   ├── attendance/         # Attendance tracking
│   │   │   ├── location/           # Real-time GPS
│   │   │   ├── leave/              # Leave management
│   │   │   ├── tasks/              # Task management
│   │   │   └── ...                 # More features
│   │   └── main.dart               # App entry
│   ├── pubspec.yaml                # Dependencies
│   └── Dockerfile                  # Production build
│
├── 📦 compose.yaml                 # Podman compose
├── 📦 compose.prod.yml             # Production compose
├── 📝 Makefile                     # Root build targets
├── 📄 CONTRIBUTING.md              # Contributor guide
└── 📄 README.md                    # This file!
```

---

## 🤝 Want to Contribute?

**We're building something big, and we want YOU to be part of it!**

### Ways to Contribute

| Type | What You'll Do |
|------|----------------|
| 🐛 **Bug Hunter** | Find and fix issues |
| ✨ **Feature Builder** | Implement new functionality |
| 📖 **Doc Writer** | Improve documentation |
| 🧪 **Test Writer** | Add tests for coverage |
| 🎨 **UI/UX Designer** | Make it beautiful |
| 💡 **Ideas** | Share your vision |

### Quick Start

```bash
# 1. Fork the repo
# 2. Clone your fork
git clone https://github.com/YOUR_USERNAME/ems-flutter.git

# 3. Create a feature branch
git checkout -b feature/awesome-feature

# 4. Make your magic
# 5. Push and PR!
```

**Read our [CONTRIBUTING.md](CONTRIBUTING.md)** for detailed guidelines!

---

## 👨‍💻 Meet The Maintainer

<div align="center">

### Hey, I'm **Prit Vasani**!

I built EmployeePro because I saw too many startups suffering with expensive, locked-down HR software. I wanted to give something back to the community.

**Let's connect:**

| Platform | Link |
|----------|------|
| 💼 **LinkedIn** | [prit-vasani-007](https://www.linkedin.com/in/prit-vasani-007/) |
| 📧 **Email** | [pritvasani2@gmail.com](mailto:pritvasani2@gmail.com) |
| 🐙 **GitHub** | [prit-007](https://github.com/prit-007) |

</div>

---

## ⭐ Show Your Support

<div align="center">

### If this project helps you, please:

**⭐ Star it** | **🍴 Fork it** | **📢 Share it**

Made with ❤️ by [Prit Vasani](https://github.com/prit-007)

</div>

---

## 📄 License

MIT License - See [LICENSE](LICENSE) for details.

