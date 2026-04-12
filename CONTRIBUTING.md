# Contributing to EmployeePro

> *"Every great software was once a conversation between developers who cared enough to collaborate."*

Thank you for your interest in contributing to **EmployeePro** — an open-source, production-grade Employee Management System (ERP) built with Go and Flutter. This document will guide you through everything you need to know to start contributing.

[![Go](https://img.shields.io/badge/Go-1.21+-00ADD8?logo=go)](https://go.dev/)
[![Flutter](https://img.shields.io/badge/Flutter-3.24+-02569B?logo=flutter)](https://flutter.dev/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-336791?logo=postgresql)](https://www.postgresql.org/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![Discord](https://img.shields.io/badge/Join-Discord-5865F2?logo=discord)](https://discord.gg/)
[![GitHub contributors](https://img.shields.io/github/contributors/prit-007/ems-flutter)](https://github.com/prit-007/ems-flutter/graphs/contributors)

---

## 1. Vision & Motivation

### Why EmployeePro Exists

Most employee management systems are either:
- ❌ **Expensive** — Enterprise ERPs cost $50+ per employee/month
- ❌ **Inflexible** — Built for specific industries with no customization
- ❌ **Closed-source** — No control over your own data
- ❌ **Complex** — Overwhelming for small teams

**EmployeePro** solves these problems:

| Problem We Solve | How We Solve It |
|-----------------|-----------------|
| **High Cost** | 100% free, open-source, self-hosted |
| **Industry Lock-in** | Pre-configured for 8 industries + full customization |
| **Data Privacy** | Self-host with complete data ownership |
| **Complexity** | Simple onboarding wizard in 4 steps |

### Our Vision

> **"Make workforce management accessible to every organization — from a 15-person startup to a 1500+ enterprise."**

We believe that:
- 🌍 **Every organization deserves powerful tools** — regardless of budget
- 🔓 **Open source is the future** — transparency builds trust
- 🤝 **Community powers innovation** — together we build better

---

## 2. Why Contribute?

### Attraction Factors

#### 🧠 Learn & Grow
- **Real-world architecture** — See how a production ERP is built
- **Full-stack experience** — Backend (Go) + Frontend (Flutter)
- **Industry patterns** — RBAC, WebSocket, Geofencing, Payroll
- **Best practices** — TDD, clean architecture, REST + WebSocket

#### 💼 Build Your Portfolio
- **Visible work** — Your contributions are publicly credited
- **Interview-ready** — Demonstrate full-stack capability
- **Code that matters** — Used by real organizations
- **Clean codebase** — Learn from well-documented code

#### 🤝 Join a Community
- **Welcoming contributors** — All skill levels welcome
- **Collaborative decisions** — Open discussions on features
- **Mentorship** — Get guidance from experienced devs
- **Networking** — Connect with developers worldwide

#### 🌟 Make an Impact
- **Solve real problems** — Organizations use this daily
- **Shape the product** — Your ideas influence the roadmap
- **Help small teams** — Empower organizations with limited budgets
- **Leave a legacy** — Be part of something bigger

---

## 3. Getting Started

### Fork the Repository

1. Visit [EmployeePro Repository](https://github.com/prit-007/ems-flutter)
2. Click the **Fork** button (top-right)
3. Select your GitHub account as the destination
4. Wait for the fork to complete

### Clone Your Fork

```bash
# Clone your forked repository
git clone https://github.com/YOUR_USERNAME/ems-flutter.git

# Navigate to the project
cd ems-flutter

# Add the original repository as upstream
git remote add upstream https://github.com/prit-007/ems-flutter.git

# Verify the remotes
git remote -v
```

### Keep Your Fork Updated

```bash
# Fetch the latest from upstream
git fetch upstream

# Merge the latest main branch
git checkout main
git merge upstream/main

# Push to your remote
git push origin main
```

---

## 4. Development Setup

### System Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| **Go** | 1.21+ | 1.22+ |
| **Flutter** | 3.24+ | 3.41+ |
| **PostgreSQL** | 15+ | 16+ |
| **Redis** | 6.0+ | 7.0+ |
| **Node.js** | 18+ | 20+ (for tooling) |
| **OS** | macOS, Linux, Windows WSL | macOS, Linux |

---

### Backend Setup (Go)

#### 1. Navigate to Backend

```bash
cd backend
```

#### 2. Install Dependencies

```bash
go mod download
```

#### 3. Configure Environment

```bash
# Copy the example environment file
cp .env.example .env
```

Edit `.env` with your database credentials:

```bash
# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=your_password
DB_NAME=employee_pro
DB_SSL_MODE=disable

# Redis Configuration
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=

# JWT Configuration
JWT_SECRET=your-super-secret-key-change-in-production
JWT_EXPIRY=24h

# Server Configuration
PORT=8080
ENVIRONMENT=development
```

#### 4. Run Migrations

```bash
# Apply migrations (using Makefile)
make migrate-up

# Or run migrations directly
go run main.go migrate up
```

#### 5. Start the Backend

```bash
# Run with hot reload (using air)
air

# Or run directly
go run main.go api
```

The backend will start on `http://localhost:8080`.

---

### Frontend Setup (Flutter)

#### 1. Navigate to Frontend

```bash
cd frontend
```

#### 2. Install Dependencies

```bash
flutter pub get
```

#### 3. Run the Application

```bash
# Run on connected device/emulator
flutter run

# Run with specific device
flutter devices
flutter run -d <device-id>
```

---

### Database Setup (Podman)

The project uses **Podman** as a Docker-compatible drop-in replacement. Use Podman compose for local services:

```bash
# Start PostgreSQL and Redis using Podman
podman-compose up -d

# Or using podman compose directly
podman compose -f compose.yaml up -d

# Start individually with podman
podman run -d \
  --name employee-pro-db \
  -e POSTGRES_PASSWORD=your_password \
  -e POSTGRES_DB=employee_pro \
  -p 5432:5432 \
  postgres:15

podman run -d \
  --name employee-pro-redis \
  -p 6379:6379 \
  redis:7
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

### VS Code Recommended Extensions

```
# Backend (Go)
golang.go
go-docb
gotests

# Frontend (Flutter)
dart-code.flutter
dart-code.dart-code

# General
editorconfig.editorconfig
github.copilot
```

---

## 5. Contribution Types

We welcome various types of contributions. Here's how you can help:

### 🐛 Bug Fixes

1. **Search existing issues** — Someone might have reported it
2. **Create a reproduction** — Minimal code to reproduce the bug
3. **Write a test** — Prevent regression
4. **Submit a PR** — With clear description

```go
// Example: Bug fix in Go
func TestAttendanceService_PunchIn_Timezone(t *testing.T) {
    // Arrange
    service := NewAttendanceService(repo, now)
    
    // Act
    result, err := service.PunchIn(ctx, userID, &Location{
        Lat: 40.7128,
        Lng: -74.0060,
    })
    
    // Assert
    assert.NoError(t, err)
    assert.NotNil(t, result.PunchInTime)
}
```

### ✨ New Features

1. **Open a discussion** — Propose your idea in Issues
2. **Wait for feedback** — Ensure alignment with vision
3. **Design the implementation** — Architecture document
4. **Build incrementally** — Small PRs are easier to review

### 📚 Documentation

- **Fix typos** — Quick win!
- **Improve examples** — Make them clearer
- **Add missing docs** — All APIs should be documented
- ** Translate** — Make it accessible globally

### 🧪 Testing

- **Write unit tests** — For new functionality
- **Add integration tests** — For critical flows
- **Improve coverage** — Focus on business logic

### 🎨 UI Improvements

- **Enhance UX** — Make it more intuitive
- **Improve accessibility** — Support screen readers
- **Responsive design** — Work on all screen sizes
- **Theming** — Support light/dark modes

---

## 6. Architecture Pattern

The backend follows the **Improwised/golang-api** boilerplate with a strict layered architecture. All new features must follow this chain:

```
models/XxxModel     →  Database queries using goqu (NOT GORM)
services/XxxService →  Business logic
controllers/api/v1/ →  HTTP handlers with JSend responses
routes/main.go      →  Route registration
```

### Key Libraries

| Layer | Library | Purpose |
|-------|---------|---------|
| Query Builder | [goqu](https://github.com/doug-martin/goqu) | Type-safe SQL building (NOT GORM) |
| JSON Response | [JSend](https://clevergo.tech/jsend) | Standardized JSON responses |
| Message Queue | [Watermill](https://github.com/ThreeDotsLabs/watermill) | Redis Pub/Sub for async processing |
| Test DB | [modernc.org/sqlite](https://github.com/ModernC/libsqlite3) | SQLite in-memory (no CGO) |
| JWT | [jwt-go](https://github.com/golang-jwt/jwt) | With `company_id` claim for multi-company |

### Error Handling

All errors use typed errors from `pkg/errors/`:
- `AppError` struct for application errors with codes
- Error wrapping for stack traces

### Response Format

All API responses follow the **JSend** specification:

```json
{
  "status": "success",
  "data": { ... }
}
```

## 7. Code Standards

### Naming Conventions

#### Backend (Go)

| Type | Convention | Example |
|------|------------|----------|
| **Files** | snake_case | `attendance_service.go` |
| **Functions** | PascalCase | `GetAttendanceByDate` |
| **Variables** | camelCase | `punchInTime` |
| **Constants** | PascalCase | `MaxRetryCount` |
| **Interfaces** | PascalCase + Agent | `AttendanceRepository` |
| **Packages** | snake_case | `models/` |

#### Frontend (Flutter)

| Type | Convention | Example |
|------|------------|----------|
| **Files** | snake_case | `attendance_service.dart` |
| **Classes** | PascalCase | `AttendanceService` |
| **Functions** | camelCase | `getAttendanceByDate` |
| **Variables** | camelCase | `punchInTime` |
| **Constants** | PascalCase | `maxRetryCount` |
| **Private members** | _camelCase | `_internalState` |

---

### Commit Messages

Follow the **Conventional Commits** standard:

```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

#### Types

| Type | Description |
|------|-------------|
| `feat` | New feature |
| `fix` | Bug fix |
| `docs` | Documentation |
| `style` | Formatting |
| `refactor` | Code restructuring |
| `test` | Tests |
| `chore` | Maintenance |

#### Examples

```
feat(attendance): add punch-out functionality

fix(location): resolve timezone offset issue

docs(readme): update installation instructions

refactor(auth): simplify JWT validation middleware
```

---

### Code Review Guidelines

#### For Reviewers

- ✅ **Be constructive** — Offer solutions, not just criticism
- ✅ **Be specific** — Point to exact lines
- ✅ **Be timely** — Review within 48 hours
- ✅ **Test changes** — Verify before approving

#### For Contributors

- ✅ **Keep PRs small** — Under 400 lines preferred
- ✅ **Respond to feedback** — Address all comments
- ✅ **Be patient** — Multiple iterations are normal
- ✅ **Ask questions** — If unclear, ask

---

## 8. Pull Request Process

### Before Submitting

1. **Ensure tests pass**
   ```bash
   # Backend
   cd backend
   go test ./... -v -count=1
   
   # Frontend
   cd frontend
   flutter analyze
   flutter test
   ```

2. **Check code formatting**
   ```bash
   # Backend
   cd backend
   go fmt ./...
   go vet ./...
   
   # Frontend
   cd frontend
   flutter format .
   dart analyze .
   ```

3. **Update documentation** — If needed
4. **Test locally** — Ensure everything works

---

### Creating a PR

1. **Create a feature branch**
   ```bash
   git checkout -b feature/my-awesome-feature
   # or
   git checkout -b fix/bug-description
   ```

2. **Make your changes**
   ```bash
   git add .
   git commit -m "feat(scope): description"
   ```

3. **Push to your fork**
   ```bash
   git push origin feature/my-awesome-feature
   ```

4. **Open a Pull Request**
   - Navigate to the original repository
   - Click "Compare & pull request"
   - Fill in the template

---

### PR Template

```markdown
## Description
[Description of what this PR does]

## Type of Change
- [ ] Bug fix (non-breaking change)
- [ ] New feature (non-breaking change)
- [ ] Breaking change (requires a major version bump)
- [ ] Documentation update

## Testing
[How is this tested?]

## Screenshots
[If applicable - UI changes]

## Checklist
- [ ] My code follows the project's style guidelines
- [ ] I have performed self-review
- [ ] I have commented complex code
- [ ] I have added tests that prove my fix works
- [ ] New and existing tests pass locally
```

---

### Review Process

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│  Submit PR  │───▶│  Reviewer   │───▶│  Required  │───▶│   Merge!   │
│             │    │  Assigned   │    │  Changes   │    │           │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
                                               │
                                               ▼
                                        ┌─────────────┐
                                        │   Approved  │
                                        │             │
                                        └─────────────┘
```

- **Initial review** — 48-72 hours
- **Address feedback** — Within 1 week
- **Final approval** — 1-2 approvals required
- **Merge** — By maintainer

---

## 9. Communication

### Code of Conduct

We are committed to a **harassment-free** experience for everyone.

#### Expected Behavior

- ✅ **Be respectful** — Treat all community members with respect
- ✅ **Be inclusive** — Welcome newcomers and diverse perspectives
- ✅ **Be constructive** — Offer helpful feedback
- ✅ **Be patient** — Remember that everyone learns

#### Unacceptable Behavior

- ❌ **Harassment** — Any form of unwelcome attention
- ❌ **Discrimination** — Based on identity, belief, or background
- ❌ **Personal attacks** — Ad hominem remarks
- ❌ **Spam** — Unsolicited promotion

#### Reporting

If you experience or witness harassment:
- 📧 **Email**: pritvasani2@gmail.com
- 🐛 **Open an Issue**: Use the "Safe Community" label

---

### Community Guidelines

| Channel | Purpose | Response Time |
|---------|---------|----------------|
| GitHub Issues | Bug reports, feature requests | 24-48 hours |
| GitHub Discussions | Q&A, ideas | 48-72 hours |
| Discord | Real-time chat | Varies |

---

## 10. Recognition

### Contributor Recognition

Every contributor deserves to be celebrated!

#### Ways We Recognize Contributors

| Type | Description |
|------|-------------|
| **GitHub Contributors** | Listed on the repository page |
| **README Attribution** | Featured contributors in README |
| **Release Notes** | Credit in every release |
| **Social Media** | Shoutouts on LinkedIn/Twitter |

#### Contributor Levels

```
🌱 First PR     ───  First contribution
🌿 Growing     ───  3+ contributions  
🌳 Veteran     ───  10+ contributions
⭐ Maintainer  ───  Ongoing project support
```

---

## 11. Contact Info

### Get in Touch

We're here to help! Reach out through any of these channels:

| Channel | Link |
|---------|------|
| 📧 **Email** | [pritvasani2@gmail.com](mailto:pritvasani2@gmail.com) |
| 💼 **LinkedIn** | [https://www.linkedin.com/in/prit-vasani007/](https://www.linkedin.com/in/prit-vasani007/) |
| 🐙 **GitHub** | [https://github.com/prit-007](https://github.com/prit-007) |

---

## 12. Quick Reference

### Podman Commands

```bash
# Start services
podman-compose up -d

# Stop services
podman-compose down

# View logs
podman-compose logs -f
```

### Makefile Targets (Backend)

```bash
cd backend
make migrate-up       # Run migrations
make migrate-down     # Rollback migrations
make generate         # Generate mocks
make lint             # Run linter
make test             # Run tests
```

### Useful Commands

```bash
# Backend
cd backend
go run main.go api              # Start API server
go run main.go migrate up       # Run migrations
go run main.go migrate down     # Rollback migrations
go test ./... -v -count=1      # Run tests
air                            # Hot reload

# Frontend
cd frontend
flutter pub get                # Install dependencies
flutter run                    # Run app
flutter analyze                # Lint code
flutter test                   # Run tests
```

### Project Structure

```
ems-flutter/
├── backend/                    # Go Fiber API (Improwised/golang-api boilerplate)
│   ├── cli/                  # Cobra commands: api, migrate, worker, dead-letter-queue
│   ├── config/               # envconfig-based configuration
│   ├── controllers/api/v1/  # HTTP handlers (JSend responses)
│   ├── database/migrations/  # SQL migrations
│   ├── middlewares/         # Auth, RBAC, error handling
│   ├── models/              # Data models with goqu queries
│   ├── pkg/                 # Shared: jwt, errors, watermill, events
│   ├── routes/              # Route registration (main.go)
│   ├── services/            # Business logic (XxxService)
│   ├── testutil/            # SQLite in-memory test helpers
│   ├── utils/               # Utilities
│   ├── app.go               # Application bootstrap
│   ├── main.go              # Entry point
│   ├── Makefile            # Build targets
│   ├── Dockerfile          # Production image
│   ├── Dockerfile.dev     # Development image
│   ├── .air.toml          # Hot reload config
│   ├── .golangci.yaml     # Linter config
│   └── .mockery.yaml     # Mock generation config
├── frontend/                  # Flutter app
│   ├── lib/
│   │   ├── core/         
│   │   │   ├── api/      # API client
│   │   │   ├── theme/    # Material 3 theme
│   │   │   ├── widgets/  # Reusable widgets
│   │   │   ├── errors/   # Typed errors
│   │   │   └── services/ # Services
│   │   ├── features/    # Feature modules
│   │   │   ├── admin/
│   │   │   ├── auth/
│   │   │   ├── attendance/
│   │   │   ├── calendar/
│   │   │   └── ...
│   │   └── main.dart
├── compose.yaml              # Root Podman compose
├── compose.prod.yml        # Production compose
├── Makefile               # Root-level targets
└── CONTRIBUTING.md       # This file!
```

---

## Thank You! ❤️

Every contribution — whether code, documentation, or feedback — makes EmployeePro better. We're excited to build something meaningful together.

> *"The best way to predict the future is to create it."* — Peter Drucker

**Let's create the future of workforce management, together.**

[![GitHub stars](https://img.shields.io/github/stars/prit-007/ems-flutter?style=social)](https://github.com/prit-007/ems-flutter)
[![GitHub forks](https://img.shields.io/github/forks/prit-007/ems-flutter?style=social)](https://github.com/prit-007/ems-flutter)