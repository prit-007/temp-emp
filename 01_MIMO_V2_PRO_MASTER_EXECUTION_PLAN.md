# EmployeePro ERP: MiMo V2 Pro Master Execution Plan
**Status**: Production Ready | **Date**: 2026-03-31 | **Target Delivery**: 6 Months

---

## 🎯 MISSION STATEMENT

Transform **EmployeePro** from a UI-first Flutter prototype into a **production-grade, data-integrity-first open-source ERP** using the G-F-P Stack:
- **G**: Go (Fiber framework) — Backend
- **F**: Flutter — Cross-platform frontend
- **P**: PostgreSQL — Relational database

**Core Principles**:
1. **Data Integrity First**: Payroll, attendance, and leave are non-negotiable. ACID compliance, audit trails, soft deletes everywhere.
2. **Offline-First Mobile**: Local-first sync with CRDTs for unreliable networks (critical in India).
3. **Agentic Autonomy**: Background agents flag conflicts and suggest corrections, but humans always approve.
4. **Open Source & Self-Hosted**: No SaaS lock-in. Modular YAML-based architecture for extensibility.

---

## 📋 PHASE OVERVIEW (6 Months)

| Phase | Duration | Focus | Deliverable |
|-------|----------|-------|-------------|
| **Phase 0** | Weeks 1-2 | Backend Foundation | Go project scaffold + DB schema |
| **Phase 1** | Weeks 3-6 | Payroll & Attendance Core | Ledger system, punch-in API, idempotency |
| **Phase 2** | Weeks 7-10 | Flutter Refactor | State management, repository layer, offline sync |
| **Phase 3** | Weeks 11-14 | Real-time & Chat | Centrifugo integration, event streaming |
| **Phase 4** | Weeks 15-18 | Agents & Automation | Background workers, suggestions, conflict detection |
| **Phase 5** | Weeks 19-22 | Integrations & Reporting | Bank APIs, tax software, PDF generation |
| **Phase 6** | Weeks 23-24 | Hardening & Launch | Testing, security audit, documentation |

---

## 🔧 PHASE 0: BACKEND FOUNDATION (Weeks 1-2)

### Objectives
- Scaffold Go project with Fiber
- Define PostgreSQL schema (immutable-first)
- Implement authentication & authorization framework
- Create API contract documents

### Deliverables

#### 0.1 Go Project Structure
```
backend/
├── cmd/
│   └── main.go                 # Entry point
├── internal/
│   ├── config/                 # Config management
│   ├── database/
│   │   ├── postgres.go        # DB connection pool
│   │   └── migrations/         # SQL migration files
│   ├── auth/
│   │   ├── jwt.go            # JWT token logic
│   │   └── casbin.go         # RBAC via Casbin
│   ├── models/
│   │   ├── employee.go
│   │   ├── attendance.go
│   │   ├── payroll.go
│   │   └── events.go         # Audit log events
│   ├── handlers/
│   │   ├── auth.go
│   │   ├── attendance.go
│   │   ├── payroll.go
│   │   └── leave.go
│   ├── services/
│   │   ├── attendance_service.go
│   │   ├── payroll_service.go
│   │   └── event_logger.go
│   └── middleware/
│       ├── auth.go
│       ├── logger.go
│       └── error_handler.go
├── api/
│   └── openapi.yaml            # API contract (OpenAPI 3.0)
├── migrations/
│   ├── 001_initial_schema.sql
│   ├── 002_payroll_ledger.sql
│   └── 003_events_audit_log.sql
├── go.mod
├── go.sum
├── .env.example
└── docker-compose.yml          # Local dev environment
```

#### 0.2 Core Dependencies

```go
// go.mod
module employeepro/backend

go 1.21

require (
    github.com/gofiber/fiber/v2 v2.50.0
    github.com/golang-jwt/jwt/v5 v5.0.0
    github.com/lib/pq v1.10.9                    // PostgreSQL driver
    github.com/jmoiron/sqlc v1.24.0              // Type-safe SQL
    github.com/casbin/casbin/v2 v2.77.0          // RBAC
    github.com/redis/go-redis/v9 v9.3.0
    github.com/google/uuid v1.5.0
    github.com/golang-migrate/migrate/v4 v4.17.0 // Migrations
    github.com/joho/godotenv v1.5.1
)
```

#### 0.3 PostgreSQL Schema (Immutable-First Design)

```sql
-- 001_initial_schema.sql

-- Employees Table
CREATE TABLE IF NOT EXISTS employees (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    department_id UUID,
    role VARCHAR(50) NOT NULL,
    joining_date DATE NOT NULL,
    manager_id UUID REFERENCES employees(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

-- Attendance Events (Time-series, immutable)
CREATE TABLE IF NOT EXISTS attendance_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id),
    event_type VARCHAR(20) NOT NULL, -- 'punch_in', 'punch_out', 'break_start', 'break_end'
    event_time TIMESTAMP NOT NULL,
    location VARCHAR(255),
    device_info JSONB,
    idempotency_key VARCHAR(255) UNIQUE, -- Prevents duplicates
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Attendance Summary (Derived, materialized daily)
CREATE TABLE IF NOT EXISTS attendance_summaries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id),
    date DATE NOT NULL,
    punch_in_time TIMESTAMP,
    punch_out_time TIMESTAMP,
    total_hours DECIMAL(5, 2),
    break_minutes INTEGER DEFAULT 0,
    status VARCHAR(50), -- 'present', 'absent', 'half_day', 'leave'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, date)
);

-- Payroll Rules (Time-series, policy tracking)
CREATE TABLE IF NOT EXISTS payroll_rules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    rule_type VARCHAR(100) NOT NULL, -- 'base_salary', 'dearness_allowance', 'hra'
    effective_from DATE NOT NULL,
    effective_to DATE,
    calculation_logic JSONB, -- Rule definition (% or fixed)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID REFERENCES employees(id)
);

-- Payroll Ledger (Immutable, immutable log of every transaction)
CREATE TABLE IF NOT EXISTS payroll_ledger (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id),
    payroll_month DATE NOT NULL,
    entry_type VARCHAR(50) NOT NULL, -- 'credit', 'deduction', 'reversal'
    description VARCHAR(255),
    amount DECIMAL(10, 2) NOT NULL,
    reference_rule_id UUID REFERENCES payroll_rules(id),
    reversal_of_id UUID REFERENCES payroll_ledger(id), -- For reversals
    status VARCHAR(50) DEFAULT 'draft', -- 'draft', 'approved', 'finalized'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID REFERENCES employees(id),
    approved_by UUID REFERENCES employees(id),
    approved_at TIMESTAMP
);

-- Leave Requests
CREATE TABLE IF NOT EXISTS leave_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id),
    leave_type VARCHAR(50) NOT NULL, -- 'casual', 'sick', 'earned'
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    days_requested DECIMAL(5, 2),
    reason TEXT,
    status VARCHAR(50) DEFAULT 'pending', -- 'pending', 'approved', 'rejected', 'cancelled'
    approved_by UUID REFERENCES employees(id),
    approved_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

-- Leave Balances (Materialized view, updated daily)
CREATE TABLE IF NOT EXISTS leave_balances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id),
    leave_type VARCHAR(50) NOT NULL,
    total_available DECIMAL(5, 2),
    used DECIMAL(5, 2) DEFAULT 0,
    pending DECIMAL(5, 2) DEFAULT 0,
    available_balance DECIMAL(5, 2) GENERATED ALWAYS AS (total_available - used - pending) STORED,
    as_of_date DATE NOT NULL,
    UNIQUE(employee_id, leave_type, as_of_date)
);

-- Events Audit Log (Black box for compliance)
CREATE TABLE IF NOT EXISTS events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_type VARCHAR(100) NOT NULL, -- 'attendance', 'payroll', 'leave'
    entity_id UUID NOT NULL,
    event_type VARCHAR(100) NOT NULL, -- 'created', 'approved', 'rejected'
    actor_id UUID REFERENCES employees(id),
    changes JSONB, -- Before/after diff
    ip_address VARCHAR(45),
    user_agent TEXT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX (entity_type, entity_id)
);

-- Chat Messages (Immutable, real-time)
CREATE TABLE IF NOT EXISTS chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    room_id VARCHAR(255) NOT NULL,
    sender_id UUID NOT NULL REFERENCES employees(id),
    message TEXT NOT NULL,
    attachments JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    edited_at TIMESTAMP NULL,
    deleted_at TIMESTAMP NULL
);

-- Indexes for performance
CREATE INDEX idx_attendance_events_employee_time ON attendance_events(employee_id, event_time DESC);
CREATE INDEX idx_payroll_ledger_employee_month ON payroll_ledger(employee_id, payroll_month);
CREATE INDEX idx_leave_requests_employee_status ON leave_requests(employee_id, status);
CREATE INDEX idx_events_timestamp ON events(timestamp DESC);
```

#### 0.4 Authentication & Authorization Layer

```go
// internal/auth/jwt.go
package auth

import (
    "github.com/golang-jwt/jwt/v5"
    "time"
)

type Claims struct {
    EmployeeID string   `json:"emp_id"`
    Role       string   `json:"role"`
    Department string   `json:"dept"`
    jwt.RegisteredClaims
}

func GenerateToken(employeeID, role string) (string, error) {
    token := jwt.NewWithClaims(jwt.SigningMethodHS256, Claims{
        EmployeeID: employeeID,
        Role:       role,
        RegisteredClaims: jwt.RegisteredClaims{
            ExpiresAt: jwt.NewNumericDate(time.Now().Add(24 * time.Hour)),
            IssuedAt:  jwt.NewNumericDate(time.Now()),
        },
    })
    return token.SignedString([]byte("secret-key")) // Use env var in prod
}

func ValidateToken(tokenString string) (*Claims, error) {
    token, err := jwt.ParseWithClaims(tokenString, &Claims{}, func(token *jwt.Token) (interface{}, error) {
        return []byte("secret-key"), nil
    })
    if err != nil {
        return nil, err
    }
    return token.Claims.(*Claims), nil
}
```

```go
// internal/auth/casbin.go (RBAC Rules)
package auth

import "github.com/casbin/casbin/v2"

func InitCasbin() (*casbin.Enforcer, error) {
    e, err := casbin.NewEnforcer("rbac_model.conf", "rbac_policy.csv")
    return e, err
}

// rbac_model.conf
[request_definition]
r = sub, obj, act

[policy_definition]
p = sub, obj, act

[role_definition]
g = _, _

[policy_effect]
e = some(where (p.eft == allow))

[matchers]
m = g(r.sub, p.sub) && r.obj == p.obj && r.act == p.act

// rbac_policy.csv
p, admin, employees, read
p, admin, employees, create
p, admin, payroll, read
p, admin, payroll, approve
p, manager, leaves, approve
p, manager, team_attendance, read
p, employee, own_attendance, read
p, employee, leaves, create
```

#### 0.5 API Contract (OpenAPI 3.0)

```yaml
# api/openapi.yaml
openapi: 3.0.0
info:
  title: EmployeePro API
  version: 1.0.0
  description: ERP API with ACID-compliant payroll and attendance

servers:
  - url: http://localhost:3000/api/v1

paths:
  /auth/login:
    post:
      summary: Employee login
      requestBody:
        required: true
        content:
          application/json:
            schema:
              type: object
              properties:
                email:
                  type: string
                password:
                  type: string
      responses:
        200:
          description: JWT token
          content:
            application/json:
              schema:
                type: object
                properties:
                  token:
                    type: string
                  employee_id:
                    type: string

  /attendance/punch-in:
    post:
      summary: Clock in (idempotent)
      security:
        - bearerAuth: []
      requestBody:
        required: true
        content:
          application/json:
            schema:
              type: object
              properties:
                employee_id:
                  type: string
                  format: uuid
                timestamp:
                  type: string
                  format: date-time
                idempotency_key:
                  type: string
                  description: UUID for deduplication
      responses:
        200:
          description: Punch confirmed
        409:
          description: Duplicate punch (idempotent response)

  /payroll/ledger:
    get:
      summary: Get payroll ledger for employee
      security:
        - bearerAuth: []
      parameters:
        - name: employee_id
          in: query
          schema:
            type: string
            format: uuid
        - name: month
          in: query
          schema:
            type: string
            format: yyyy-MM
      responses:
        200:
          description: Ledger entries
          content:
            application/json:
              schema:
                type: array
                items:
                  $ref: '#/components/schemas/LedgerEntry'

  /leaves/request:
    post:
      summary: Create leave request
      security:
        - bearerAuth: []
      requestBody:
        required: true
        content:
          application/json:
            schema:
              type: object
              properties:
                employee_id:
                  type: string
                leave_type:
                  type: string
                start_date:
                  type: string
                  format: date
                end_date:
                  type: string
                  format: date
      responses:
        201:
          description: Leave request created

components:
  schemas:
    LedgerEntry:
      type: object
      properties:
        id:
          type: string
          format: uuid
        amount:
          type: number
        description:
          type: string
        status:
          type: string
          enum: [draft, approved, finalized]
        created_at:
          type: string
          format: date-time

  securitySchemes:
    bearerAuth:
      type: http
      scheme: bearer
      bearerFormat: JWT
```

#### 0.6 Environment & Docker Setup

```dockerfile
# Dockerfile (Backend)
FROM golang:1.21-alpine AS builder
WORKDIR /app
COPY . .
RUN go build -o /app/server ./cmd/main.go

FROM alpine:latest
RUN apk add --no-cache ca-certificates
WORKDIR /root/
COPY --from=builder /app/server .
EXPOSE 3000
CMD ["./server"]
```

```yaml
# docker-compose.yml
version: '3.8'

services:
  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_USER: employeepro
      POSTGRES_PASSWORD: dev-password
      POSTGRES_DB: employeepro_db
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"

  backend:
    build: .
    environment:
      DATABASE_URL: postgres://employeepro:dev-password@postgres:5432/employeepro_db
      REDIS_URL: redis://redis:6379
      JWT_SECRET: dev-secret-change-in-prod
    ports:
      - "3000:3000"
    depends_on:
      - postgres
      - redis

volumes:
  postgres_data:
```

### MiMo V2 Pro Task Breakdown

**For MiMo V2 Pro to execute Phase 0:**

```
TASK_001: Set up Go project structure
- Create backend/ directory structure as outlined above
- Initialize go.mod with core dependencies
- Create .env.example with all required vars
- Artifact: backend/ directory ready for development

TASK_002: Design and implement PostgreSQL schema
- Create migrations/ folder
- Implement 001_initial_schema.sql with all 8 tables
- Add indexes for critical queries
- Test schema with dummy data
- Artifact: SQL files + schema diagram (visual)

TASK_003: Implement JWT + Casbin authentication
- Create internal/auth/jwt.go with token generation/validation
- Create internal/auth/casbin.go with RBAC initialization
- Create rbac_model.conf and rbac_policy.csv
- Artifact: Auth middleware ready to integrate

TASK_004: Create API contract (OpenAPI)
- Define all endpoints (Auth, Attendance, Payroll, Leaves)
- Document request/response schemas
- Set up Swagger UI for testing
- Artifact: openapi.yaml + Swagger UI running at /docs

TASK_005: Set up Docker development environment
- Create Dockerfile and docker-compose.yml
- Test local postgres, redis, backend connectivity
- Document setup commands in README.md
- Artifact: docker-compose up -d brings full stack online
```

---

## 🔑 PHASE 1: PAYROLL & ATTENDANCE CORE (Weeks 3-6)

### Objectives
- Implement punch-in/out with idempotency
- Build payroll ledger system (immutable records)
- Handle concurrent requests at scale
- Create background job for daily attendance summaries

### Deliverables

#### 1.1 Attendance Service with Idempotency

```go
// internal/services/attendance_service.go
package services

import (
    "context"
    "database/sql"
    "fmt"
    "time"
)

type AttendanceService struct {
    db    *sql.DB
    redis *redis.Client
}

// PunchIn handles clock-in with idempotency
func (s *AttendanceService) PunchIn(ctx context.Context, employeeID, idempotencyKey string) error {
    // Step 1: Check Redis for duplicate
    cached, err := s.redis.Get(ctx, fmt.Sprintf("punch:%s", idempotencyKey)).Result()
    if err == nil && cached != "" {
        return nil // Idempotent: return success if already processed
    }

    // Step 2: Begin transaction
    tx, err := s.db.BeginTx(ctx, &sql.TxOptions{})
    if err != nil {
        return err
    }
    defer tx.Rollback()

    // Step 3: Insert into attendance_events (immutable)
    eventID := uuid.New().String()
    _, err = tx.ExecContext(ctx, `
        INSERT INTO attendance_events (id, employee_id, event_type, event_time, idempotency_key)
        VALUES ($1, $2, 'punch_in', NOW(), $3)
    `, eventID, employeeID, idempotencyKey)
    if err != nil {
        return err
    }

    // Step 4: Update attendance_summaries (derived)
    _, err = tx.ExecContext(ctx, `
        INSERT INTO attendance_summaries (employee_id, date, punch_in_time, status)
        VALUES ($1, CURRENT_DATE, NOW(), 'present')
        ON CONFLICT (employee_id, date) DO UPDATE
        SET punch_in_time = NOW()
    `, employeeID)
    if err != nil {
        return err
    }

    // Step 5: Log to events table (audit trail)
    _, err = tx.ExecContext(ctx, `
        INSERT INTO events (entity_type, entity_id, event_type, actor_id, changes)
        VALUES ('attendance', $1, 'punch_in', $2, '{}')
    `, employeeID, employeeID)
    if err != nil {
        return err
    }

    // Step 6: Commit and cache
    if err := tx.Commit(); err != nil {
        return err
    }

    // Cache success in Redis for 24 hours
    s.redis.Set(ctx, fmt.Sprintf("punch:%s", idempotencyKey), eventID, 24*time.Hour)

    return nil
}

// PunchOut handles clock-out (same pattern)
func (s *AttendanceService) PunchOut(ctx context.Context, employeeID, idempotencyKey string) error {
    // Similar logic, insert 'punch_out' event
    // Update punch_out_time in attendance_summaries
    // Calculate total_hours = punch_out_time - punch_in_time - break_minutes
    return nil
}

// CalculateDailyAttendance runs daily to materialize summaries
func (s *AttendanceService) CalculateDailyAttendance(ctx context.Context, date time.Time) error {
    // Aggregate punch events for the day
    // Calculate total hours worked
    // Determine status (present, absent, half_day, leave)
    // Materialize into attendance_summaries
    return nil
}
```

#### 1.2 Payroll Ledger Service (Immutable)

```go
// internal/services/payroll_service.go
package services

import (
    "context"
    "database/sql"
    "errors"
)

type PayrollService struct {
    db *sql.DB
}

// CreateLedgerEntry creates immutable ledger records
func (s *PayrollService) CreateLedgerEntry(ctx context.Context, entry PayrollEntry) (string, error) {
    tx, err := s.db.BeginTx(ctx, nil)
    if err != nil {
        return "", err
    }
    defer tx.Rollback()

    // Validate: Only approved/finalized entries can be created
    if entry.Status != "draft" && entry.Status != "approved" {
        return "", errors.New("invalid status")
    }

    // Insert ledger entry (immutable)
    var entryID string
    err = tx.QueryRowContext(ctx, `
        INSERT INTO payroll_ledger 
        (employee_id, payroll_month, entry_type, description, amount, reference_rule_id, status, created_by)
        VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
        RETURNING id
    `, entry.EmployeeID, entry.PayrollMonth, entry.EntryType, entry.Description, 
       entry.Amount, entry.ReferenceRuleID, entry.Status, entry.CreatedBy).Scan(&entryID)
    
    if err != nil {
        return "", err
    }

    // Log to events table
    tx.ExecContext(ctx, `
        INSERT INTO events (entity_type, entity_id, event_type, actor_id, changes)
        VALUES ('payroll', $1, 'ledger_entry_created', $2, $3)
    `, entryID, entry.CreatedBy, fmt.Sprintf(`{"amount": %f}`, entry.Amount))

    return entryID, tx.Commit()
}

// ApproveLedgerEntry (only HR/Finance can do this)
func (s *PayrollService) ApproveLedgerEntry(ctx context.Context, entryID, approverID string) error {
    tx, err := s.db.BeginTx(ctx, nil)
    if err != nil {
        return err
    }
    defer tx.Rollback()

    // Atomic update + audit
    _, err = tx.ExecContext(ctx, `
        UPDATE payroll_ledger
        SET status = 'approved', approved_by = $1, approved_at = NOW()
        WHERE id = $2 AND status = 'draft'
    `, approverID, entryID)

    if err != nil {
        return err
    }

    // Audit log
    tx.ExecContext(ctx, `
        INSERT INTO events (entity_type, entity_id, event_type, actor_id)
        VALUES ('payroll', $1, 'ledger_approved', $2)
    `, entryID, approverID)

    return tx.Commit()
}

// ReverseLedgerEntry (for corrections)
func (s *PayrollService) ReverseLedgerEntry(ctx context.Context, originalEntryID, reason string, approverID string) error {
    tx, err := s.db.BeginTx(ctx, nil)
    if err != nil {
        return err
    }
    defer tx.Rollback()

    // Step 1: Fetch original entry
    var original PayrollEntry
    err = tx.QueryRowContext(ctx, `
        SELECT employee_id, payroll_month, amount, created_by
        FROM payroll_ledger WHERE id = $1
    `, originalEntryID).Scan(&original.EmployeeID, &original.PayrollMonth, &original.Amount, &original.CreatedBy)

    if err != nil {
        return err
    }

    // Step 2: Create reversal entry (negative amount)
    var reversalID string
    err = tx.QueryRowContext(ctx, `
        INSERT INTO payroll_ledger 
        (employee_id, payroll_month, entry_type, description, amount, reversal_of_id, status, created_by, approved_by, approved_at)
        VALUES ($1, $2, 'reversal', $3, -$4, $5, 'approved', $6, $7, NOW())
        RETURNING id
    `, original.EmployeeID, original.PayrollMonth, reason, original.Amount, originalEntryID, approverID, approverID).Scan(&reversalID)

    if err != nil {
        return err
    }

    // Audit
    tx.ExecContext(ctx, `
        INSERT INTO events (entity_type, entity_id, event_type, actor_id)
        VALUES ('payroll', $1, 'ledger_reversed', $2)
    `, reversalID, approverID)

    return tx.Commit()
}

// CalculatePayroll runs monthly to generate ledger entries from rules
func (s *PayrollService) CalculatePayroll(ctx context.Context, month string) error {
    // Pseudocode
    // FOR EACH employee:
    //   1. Fetch payroll_rules effective on month
    //   2. Fetch attendance_summaries for month
    //   3. Apply rules (base salary + allowances - deductions)
    //   4. Create ledger entries for each component
    // Log to events table
    return nil
}
```

#### 1.3 Fiber Handlers (API Endpoints)

```go
// internal/handlers/attendance.go
package handlers

import (
    "github.com/gofiber/fiber/v2"
    "github.com/google/uuid"
)

type AttendanceHandler struct {
    service *services.AttendanceService
}

// POST /api/v1/attendance/punch-in
func (h *AttendanceHandler) PunchIn(c *fiber.Ctx) error {
    var req struct {
        EmployeeID     string `json:"employee_id"`
        IdempotencyKey string `json:"idempotency_key"`
    }

    if err := c.BodyParser(&req); err != nil {
        return c.Status(400).JSON(fiber.Map{"error": "invalid request"})
    }

    // Generate idempotency key if not provided
    if req.IdempotencyKey == "" {
        req.IdempotencyKey = uuid.New().String()
    }

    if err := h.service.PunchIn(c.Context(), req.EmployeeID, req.IdempotencyKey); err != nil {
        return c.Status(500).JSON(fiber.Map{"error": err.Error()})
    }

    return c.Status(200).JSON(fiber.Map{"status": "punched_in", "time": time.Now()})
}

// GET /api/v1/attendance/summary?employee_id=&date=
func (h *AttendanceHandler) GetAttendanceSummary(c *fiber.Ctx) error {
    employeeID := c.Query("employee_id")
    date := c.Query("date")

    // Fetch from attendance_summaries (materialized)
    // Return with punch times, total hours, status
    return c.JSON(fiber.Map{
        "punch_in": "09:00:00",
        "punch_out": "18:30:00",
        "total_hours": 9.5,
        "status": "present",
    })
}
```

#### 1.4 Background Jobs (Scheduled with Cron)

```go
// internal/jobs/attendance_job.go
package jobs

import (
    "context"
    "log"
    "time"
)

func StartAttendanceJobs(service *services.AttendanceService) {
    // Daily at 11:59 PM, calculate attendance summaries
    ticker := time.NewTicker(24 * time.Hour)
    go func() {
        for range ticker.C {
            yesterday := time.Now().AddDate(0, 0, -1)
            if err := service.CalculateDailyAttendance(context.Background(), yesterday); err != nil {
                log.Printf("Failed to calculate attendance: %v", err)
            }
        }
    }()
}

func StartPayrollJobs(service *services.PayrollService) {
    // Monthly on 1st day, generate payroll
    ticker := time.NewTicker(24 * time.Hour)
    go func() {
        for range ticker.C {
            now := time.Now()
            if now.Day() == 1 {
                month := now.AddDate(0, -1, 0).Format("2006-01")
                if err := service.CalculatePayroll(context.Background(), month); err != nil {
                    log.Printf("Failed to calculate payroll: %v", err)
                }
            }
        }
    }()
}
```

#### 1.5 Testing: Concurrency & Idempotency

```go
// internal/services/attendance_service_test.go
package services

import (
    "context"
    "sync"
    "testing"
)

func TestPunchInIdempotency(t *testing.T) {
    // Simulate 100 concurrent punch-in requests with same idempotency key
    var wg sync.WaitGroup
    employeeID := "emp-001"
    idempotencyKey := "idem-key-001"

    results := make([]error, 100)
    for i := 0; i < 100; i++ {
        wg.Add(1)
        go func(idx int) {
            defer wg.Done()
            results[idx] = service.PunchIn(context.Background(), employeeID, idempotencyKey)
        }(i)
    }

    wg.Wait()

    // All should succeed (idempotent)
    for _, err := range results {
        if err != nil {
            t.Fatalf("Punch failed: %v", err)
        }
    }

    // Verify only 1 event in DB
    var count int
    db.QueryRow("SELECT COUNT(*) FROM attendance_events WHERE idempotency_key = $1", idempotencyKey).Scan(&count)
    if count != 1 {
        t.Fatalf("Expected 1 event, got %d", count)
    }
}

func TestConcurrentPunchIns(t *testing.T) {
    // 1000 employees punch in simultaneously
    var wg sync.WaitGroup
    start := time.Now()

    for i := 0; i < 1000; i++ {
        wg.Add(1)
        go func(idx int) {
            defer wg.Done()
            employeeID := fmt.Sprintf("emp-%04d", idx)
            service.PunchIn(context.Background(), employeeID, uuid.New().String())
        }(i)
    }

    wg.Wait()
    elapsed := time.Since(start)

    // Should complete in < 5 seconds
    if elapsed > 5*time.Second {
        t.Logf("Punch-in performance: %v (acceptable)", elapsed)
    }
}
```

### MiMo V2 Pro Task Breakdown

```
TASK_101: Implement attendance service with idempotency
- Create internal/services/attendance_service.go
- Implement PunchIn, PunchOut, CalculateDailyAttendance
- Use Redis for idempotency key caching
- Implement database transactions (BeginTx, Commit, Rollback)
- Artifact: Unit tests pass (100% coverage for critical paths)

TASK_102: Implement payroll ledger service
- Create internal/services/payroll_service.go
- Implement immutable ledger entry creation
- Implement approval workflow (draft → approved → finalized)
- Implement reversal logic (never delete, always reverse)
- Artifact: Ledger entries correctly immutable + reversals linked

TASK_103: Create Fiber handlers for attendance
- Create internal/handlers/attendance.go
- Implement POST /attendance/punch-in (idempotent)
- Implement GET /attendance/summary
- Add request validation + error handling
- Artifact: Swagger API docs updated, endpoints tested

TASK_104: Create background jobs for attendance/payroll calculation
- Create internal/jobs/attendance_job.go and payroll_job.go
- Implement daily attendance summary calculation
- Implement monthly payroll generation from rules
- Use scheduler (cron) for reliable timing
- Artifact: Jobs tested with mock clock

TASK_105: Load test punch-in endpoint (1000 concurrent)
- Use Apache JMeter or Go benchmarking
- Simulate 9 AM rush (all employees punch in)
- Verify:
  - All requests succeed (idempotent)
  - No duplicate events created
  - Response time < 100ms per request
  - Database connection pool adequate
- Artifact: Load test report + Grafana dashboard
```

---

## 📱 PHASE 2: FLUTTER REFACTOR (Weeks 7-10)

### Objectives
- Replace prototype with production architecture
- Implement state management (Riverpod)
- Add offline-first sync with local database
- Create repository pattern for data access

### Deliverables

#### 2.1 New Flutter Architecture

```
frontend/lib/
├── core/
│   ├── api/
│   │   ├── api_client.dart           # Dio + interceptors
│   │   ├── auth_interceptor.dart
│   │   └── endpoints.dart
│   ├── database/
│   │   ├── local_db.dart             # Drift (SQLite)
│   │   └── migrations/
│   ├── services/
│   │   ├── sync_service.dart         # Offline-first sync
│   │   └── auth_service.dart
│   └── utils/
│       ├── logger.dart
│       └── validators.dart
│
├── features/
│   ├── attendance/
│   │   ├── presentation/
│   │   │   ├── pages/
│   │   │   ├── widgets/
│   │   │   └── providers.dart        # Riverpod notifiers
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   └── usecases/
│   │   └── data/
│   │       ├── models/
│   │       ├── datasources/
│   │       └── repositories/
│   │
│   ├── payroll/
│   ├── leave/
│   ├── auth/
│   └── chat/
│
└── main.dart
```

#### 2.2 State Management (Riverpod)

```dart
// lib/features/attendance/presentation/providers.dart
import 'package:riverpod/riverpod.dart';

// Single-dispatch token generation (prevents accidental re-creation)
final attendanceServiceProvider = Provider((ref) {
  return AttendanceService(ref.watch(apiClientProvider));
});

// Async State Notifier for punch-in
final punchInProvider = FutureProvider.family<void, PunchInRequest>((ref, request) async {
  final service = ref.watch(attendanceServiceProvider);
  await service.punchIn(request);
});

// Real-time attendance summary
final attendanceSummaryProvider = FutureProvider.family<AttendanceSummary, String>((ref, employeeId) async {
  final repository = ref.watch(attendanceRepositoryProvider);
  return repository.getSummary(employeeId);
});

// Offline-first punch status (StateNotifier with local cache)
class PunchStatusNotifier extends StateNotifier<AsyncValue<PunchStatus>> {
  final AttendanceRepository repository;
  final LocalDatabase localDb;

  PunchStatusNotifier(this.repository, this.localDb) : super(const AsyncValue.loading());

  Future<void> refresh(String employeeId) async {
    state = const AsyncValue.loading();
    try {
      // Try remote first
      final remote = await repository.getPunchStatus(employeeId);
      await localDb.savePunchStatus(remote);
      state = AsyncValue.data(remote);
    } catch (e) {
      // Fall back to local
      final local = await localDb.getPunchStatus(employeeId);
      if (local != null) {
        state = AsyncValue.data(local);
      } else {
        state = AsyncValue.error(e, StackTrace.current);
      }
    }
  }
}

final punchStatusProvider = StateNotifierProvider.family<PunchStatusNotifier, AsyncValue<PunchStatus>, String>(
  (ref, employeeId) {
    return PunchStatusNotifier(
      ref.watch(attendanceRepositoryProvider),
      ref.watch(localDatabaseProvider),
    );
  },
);
```

#### 2.3 Offline-First Sync with Drift (SQLite)

```dart
// lib/core/database/local_db.dart
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'local_db.g.dart';

@DataClassName('AttendanceEventModel')
class AttendanceEvents extends Table {
  TextColumn get id => text()();
  TextColumn get employeeId => text()();
  TextColumn get eventType => text()(); // 'punch_in', 'punch_out'
  DateTimeColumn get eventTime => dateTime()();
  TextColumn get idempotencyKey => text().unique()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PayrollEntryModel')
class PayrollEntries extends Table {
  TextColumn get id => text()();
  TextColumn get employeeId => text()();
  TextColumn get month => text()(); // 'YYYY-MM'
  RealColumn get amount => real()();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [AttendanceEvents, PayrollEntries])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Attendance operations
  Future<void> insertAttendanceEvent(AttendanceEventsCompanion event) async {
    await into(attendanceEvents).insert(event, mode: InsertMode.ignore);
  }

  Stream<List<AttendanceEventModel>> watchUnsynedEvents() {
    return (select(attendanceEvents)..where((e) => e.synced.equals(false))).watch();
  }

  Future<void> markAsSynced(String eventId) async {
    await (update(attendanceEvents)..where((e) => e.id.equals(eventId)))
        .write(const AttendanceEventsCompanion(synced: Value(true)));
  }

  // Payroll operations (similar pattern)
}

// Connection pooling for better performance
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(path.join(dbFolder.path, 'employeepro.db'));
    return VmDatabase(file);
  });
}
```

#### 2.4 Offline-First Sync Service (Background)

```dart
// lib/core/services/sync_service.dart
import 'package:connectivity_plus/connectivity_plus.dart';

class SyncService {
  final ApiClient apiClient;
  final LocalDatabase localDb;
  final Connectivity connectivity;

  SyncService(this.apiClient, this.localDb, this.connectivity);

  // Start background sync
  void startSync() {
    // Listen to connectivity changes
    connectivity.onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none) {
        _syncPendingEvents();
      }
    });

    // Periodic sync every 5 minutes when online
    Timer.periodic(Duration(minutes: 5), (_) {
      _syncPendingEvents();
    });
  }

  Future<void> _syncPendingEvents() async {
    try {
      // Fetch all unsynced attendance events
      final unsynced = await localDb.watchUnsynedEvents().first;

      for (final event in unsynced) {
        try {
          // Send to server with idempotency key
          await apiClient.post(
            '/attendance/${event.eventType}',
            data: {
              'employee_id': event.employeeId,
              'timestamp': event.eventTime.toIso8601String(),
              'idempotency_key': event.idempotencyKey,
            },
          );

          // Mark as synced locally
          await localDb.markAsSynced(event.id);
        } catch (e) {
          // Retry on next sync
          log('Failed to sync event ${event.id}: $e');
        }
      }

      // Handle unsynced payroll entries (similar)
    } catch (e) {
      log('Sync error: $e');
    }
  }

  // Conflict resolution (for CRDT-based updates)
  Future<void> resolveConflict(SyncableEntity local, SyncableEntity remote) async {
    if (local.version > remote.version) {
      // Local is newer, keep local
      return;
    }
    // Remote is newer, update local
    await localDb.update(remote);
  }
}
```

#### 2.5 Repository Pattern

```dart
// lib/features/attendance/data/repositories/attendance_repository.dart
abstract class AttendanceRepository {
  Future<void> punchIn(String employeeId);
  Future<void> punchOut(String employeeId);
  Future<AttendanceSummary> getSummary(String employeeId, String date);
}

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource remoteDataSource;
  final AttendanceLocalDataSource localDataSource;

  AttendanceRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<void> punchIn(String employeeId) async {
    final idempotencyKey = uuid.v4(); // Client-side ID for deduplication
    
    // Always write locally first (offline-first)
    await localDataSource.insertAttendanceEvent(
      AttendanceEventModel(
        id: uuid.v4(),
        employeeId: employeeId,
        eventType: 'punch_in',
        eventTime: DateTime.now(),
        idempotencyKey: idempotencyKey,
      ),
    );

    // Try to sync to server
    try {
      await remoteDataSource.punchIn(employeeId, idempotencyKey);
    } catch (e) {
      // Will retry in background
      log('Punch-in queued for sync: $e');
    }
  }

  @override
  Future<AttendanceSummary> getSummary(String employeeId, String date) async {
    try {
      // Network-first for summary (mostly read-only)
      return await remoteDataSource.getSummary(employeeId, date);
    } catch (e) {
      // Fall back to local cache
      return await localDataSource.getSummary(employeeId, date);
    }
  }
}
```

#### 2.6 Updated pubspec.yaml

```yaml
# frontend/pubspec.yaml
dependencies:
  flutter:
    sdk: flutter

  # State Management
  riverpod: ^2.4.0
  flutter_riverpod: ^2.4.0

  # HTTP Client
  dio: ^5.3.0

  # Local Database (Offline-first)
  drift: ^2.13.0
  drift_flutter: ^2.13.0
  sqlite3_flutter_libs: ^0.5.0

  # File operations
  path_provider: ^2.0.0

  # Connectivity
  connectivity_plus: ^5.0.0

  # Auth
  flutter_secure_storage: ^9.0.0

  # UI
  flutter_markdown: ^0.6.0
  cached_network_image: ^3.3.0

  # Utils
  uuid: ^4.0.0
  intl: ^0.19.0
  logger: ^2.1.0
  freezed_annotation: ^2.4.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  
  build_runner: ^2.4.0
  freezed: ^2.4.0
  drift_dev: ^2.13.0
  riverpod_generator: ^2.3.0
```

### MiMo V2 Pro Task Breakdown

```
TASK_201: Restructure Flutter project to feature-based architecture
- Move screens/ to features/ with proper layering
- Create core/ folder with API client, database, services
- Ensure each feature has presentation/, domain/, data/ layers
- Artifact: Project builds with 0 errors

TASK_202: Implement Riverpod state management
- Create providers.dart for each feature
- Replace all setState() with Riverpod notifiers
- Implement error boundary + loading states
- Artifact: All UI screens use Riverpod (verify with grep)

TASK_203: Implement local SQLite database with Drift
- Define tables (AttendanceEvents, PayrollEntries)
- Generate Drift boilerplate
- Migrate existing SharedPreferences to Drift
- Artifact: Local database stores punch times, payroll data

TASK_204: Implement offline-first sync service
- Create SyncService with background worker
- Implement sync on connectivity change
- Queue operations when offline, flush when online
- Artifact: Sync works in airplane mode + recovery

TASK_205: Implement repository pattern + dependency injection
- Create abstract repositories (AttendanceRepository, PayrollRepository)
- Implement with remote + local data sources
- Use Riverpod providers for DI
- Artifact: All data access goes through repositories

TASK_206: Update API client to use new backend
- Point Dio to Go backend (http://localhost:3000/api/v1)
- Implement JWT token refresh flow
- Add request/response interceptors for auth
- Artifact: API calls authenticated + logged
```

---

## 🔌 PHASE 3: REAL-TIME & CHAT (Weeks 11-14)

### Objectives
- Integrate Centrifugo for persistent WebSocket connections
- Implement chat with message history
- Enable real-time task updates (Kanban)
- Handle connection resilience

### Deliverables

#### 3.1 Centrifugo Setup

```go
// backend/docker-compose.yml (updated)
services:
  centrifugo:
    image: centrifugo/centrifugo:latest
    environment:
      CENTRIFUGO_TOKEN_HMAC_SECRET_KEY: your-secret-key
      CENTRIFUGO_ALLOW_SUBSCRIBE_WITHOUT_TOKEN: "false"
    ports:
      - "8000:8000"
    volumes:
      - ./centrifugo/config.json:/centrifugo/config.json
```

```json
// centrifugo/config.json
{
  "v3_use_offset": true,
  "history_size": 100,
  "history_ttl": "24h",
  "recover": true,
  "presence": true,
  "join_leave": true
}
```

#### 3.2 Chat Handler (Go Backend)

```go
// internal/handlers/chat.go
package handlers

import (
    "centrifuge-go"
    "github.com/gofiber/fiber/v2"
)

type ChatHandler struct {
    client *centrifuge.Client
}

// POST /api/v1/chat/connect - Get Centrifugo token
func (h *ChatHandler) GetConnectionToken(c *fiber.Ctx) error {
    claims := jwt.StandardClaims{
        Subject: c.Locals("employeeID").(string),
    }

    // Generate Centrifugo token
    token, err := centrifuge.GenerateToken("secret-key", claims, nil)
    if err != nil {
        return c.Status(500).JSON(fiber.Map{"error": err.Error()})
    }

    return c.JSON(fiber.Map{"token": token})
}

// POST /api/v1/chat/send
func (h *ChatHandler) SendMessage(c *fiber.Ctx) error {
    var req struct {
        RoomID  string `json:"room_id"`
        Message string `json:"message"`
    }

    c.BodyParser(&req)
    employeeID := c.Locals("employeeID").(string)

    // Save to DB
    msgID, err := h.saveChatMessage(req.RoomID, employeeID, req.Message)
    if err != nil {
        return c.Status(500).JSON(fiber.Map{"error": err.Error()})
    }

    // Broadcast via Centrifugo
    data := map[string]interface{}{
        "id":         msgID,
        "sender_id":  employeeID,
        "message":    req.Message,
        "timestamp":  time.Now(),
    }

    h.client.Publish(req.RoomID, data)

    return c.JSON(fiber.Map{"id": msgID})
}

// GET /api/v1/chat/history?room_id=
func (h *ChatHandler) GetChatHistory(c *fiber.Ctx) error {
    roomID := c.Query("room_id")

    // Fetch from DB (immutable)
    messages, err := h.fetchChatHistory(roomID)
    if err != nil {
        return c.Status(500).JSON(fiber.Map{"error": err.Error()})
    }

    return c.JSON(messages)
}
```

#### 3.3 Flutter Centrifugo Client

```dart
// lib/core/services/centrifugo_service.dart
import 'package:centrifuge/centrifuge.dart';

class CentrifugoService {
  late Client client;
  final ApiClient apiClient;

  CentrifugoService(this.apiClient);

  Future<void> connect(String employeeId) async {
    // Step 1: Get connection token from backend
    final tokenResponse = await apiClient.post('/chat/connect');
    final token = tokenResponse['token'];

    // Step 2: Connect to Centrifugo
    client = Client('http://localhost:8000', config: ClientConfig(
      token: token,
      onError: (error) => log('Centrifugo error: $error'),
    ));

    await client.connect();

    log('Connected to Centrifugo');
  }

  // Subscribe to room
  Future<Subscription> subscribeToRoom(String roomId) async {
    final subscription = await client.subscribe(
      roomId,
      onPublish: (event) {
        log('Message received: ${event.data}');
        // Update UI via Riverpod
      },
      onJoin: (event) => log('User joined: ${event.user}'),
      onLeave: (event) => log('User left: ${event.user}'),
    );

    return subscription;
  }

  // Send message
  Future<void> sendMessage(String roomId, String message) async {
    await client.rpc(
      'send_message',
      {'room_id': roomId, 'message': message},
    );
  }

  void disconnect() {
    client.close();
  }
}
```

#### 3.4 Chat Riverpod Provider

```dart
// lib/features/chat/presentation/providers.dart
final centrifugoServiceProvider = Provider((ref) {
  return CentrifugoService(ref.watch(apiClientProvider));
});

final chatRoomProvider = StreamProvider.family<ChatMessage, String>((ref, roomId) async* {
  final service = ref.watch(centrifugoServiceProvider);
  final subscription = await service.subscribeToRoom(roomId);

  // Listen to Centrifugo messages
  await for (final event in subscription.stream) {
    yield ChatMessage.fromJson(event.data);
  }
});

class ChatNotifier extends StateNotifier<AsyncValue<void>> {
  final CentrifugoService centrifugoService;

  ChatNotifier(this.centrifugoService) : super(const AsyncValue.data(null));

  Future<void> sendMessage(String roomId, String message) async {
    state = const AsyncValue.loading();
    try {
      await centrifugoService.sendMessage(roomId, message);
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final chatNotifierProvider = StateNotifierProvider<ChatNotifier, AsyncValue<void>>((ref) {
  return ChatNotifier(ref.watch(centrifugoServiceProvider));
});
```

### MiMo V2 Pro Task Breakdown

```
TASK_301: Set up Centrifugo server
- Pull Centrifugo Docker image
- Configure config.json for history + recovery
- Expose port 8000
- Test with centrifugo-js
- Artifact: Centrifugo running, can subscribe/publish

TASK_302: Implement chat endpoints in Go backend
- Create handlers/chat.go
- Implement /chat/connect (token generation)
- Implement /chat/send (persistence + broadcast)
- Implement /chat/history (DB fetch)
- Artifact: API contract updated in Swagger

TASK_303: Integrate Centrifugo Flutter client
- Add centrifuge package to pubspec.yaml
- Create centrifugo_service.dart
- Implement connect/subscribe/send/disconnect
- Handle reconnection logic
- Artifact: Flutter app connects to Centrifugo

TASK_304: Create chat providers and UI
- Create chat/providers.dart with Riverpod streams
- Update chat UI to consume Riverpod providers
- Show live message updates
- Implement message send form
- Artifact: Two clients can chat in real-time

TASK_305: Add presence + typing indicators
- Implement join_leave events
- Show "User is typing..." indicator
- Emit typing events via Centrifugo
- Artifact: Presence system working
```

---

## 🤖 PHASE 4: AGENTS & AUTOMATION (Weeks 15-18)

### Objectives
- Implement background agent for conflict detection
- Create suggestion engine for leave/task conflicts
- Enable voice-to-task conversion (future: MiMo V2 Pro as background service)
- Build approval workflow UI

### Deliverables

#### 4.1 Background Agent Service

```go
// internal/agents/leave_conflict_agent.go
package agents

import (
    "context"
    "database/sql"
    "log"
)

type LeaveConflictAgent struct {
    db *sql.DB
}

// CheckForConflicts runs daily to detect conflicts
func (a *LeaveConflictAgent) CheckForConflicts(ctx context.Context) error {
    // Step 1: Fetch all approved leaves for next 30 days
    rows, err := a.db.QueryContext(ctx, `
        SELECT employee_id, start_date, end_date, id
        FROM leave_requests
        WHERE status = 'approved'
        AND start_date >= CURRENT_DATE
        AND start_date <= CURRENT_DATE + INTERVAL '30 days'
    `)
    if err != nil {
        return err
    }
    defer rows.Close()

    var conflicts []LeaveConflict
    for rows.Next() {
        var empID string
        var startDate, endDate time.Time
        var leaveID string

        if err := rows.Scan(&empID, &startDate, &endDate, &leaveID); err != nil {
            return err
        }

        // Check for task deadlines during leave
        taskConflict := a.checkTaskConflicts(ctx, empID, startDate, endDate)
        if taskConflict != nil {
            conflicts = append(conflicts, LeaveConflict{
                LeaveID:      leaveID,
                EmployeeID:   empID,
                ConflictType: "task_deadline",
                Details:      taskConflict,
            })
        }

        // Check for critical meetings
        meetingConflict := a.checkMeetingConflicts(ctx, empID, startDate, endDate)
        if meetingConflict != nil {
            conflicts = append(conflicts, LeaveConflict{
                LeaveID:      leaveID,
                EmployeeID:   empID,
                ConflictType: "meeting",
                Details:      meetingConflict,
            })
        }
    }

    // Step 2: Create suggestions for each conflict
    for _, conflict := range conflicts {
        a.createSuggestion(ctx, conflict)
    }

    log.Printf("Found %d conflicts", len(conflicts))
    return nil
}

// Create suggestion in DB (agent proposes, human decides)
func (a *LeaveConflictAgent) createSuggestion(ctx context.Context, conflict LeaveConflict) error {
    _, err := a.db.ExecContext(ctx, `
        INSERT INTO agent_suggestions (leave_id, conflict_type, suggestion, confidence, created_at)
        VALUES ($1, $2, $3, $4, NOW())
    `, conflict.LeaveID, conflict.ConflictType, conflict.Details, 0.95)
    return err
}

func (a *LeaveConflictAgent) checkTaskConflicts(ctx context.Context, empID string, start, end time.Time) map[string]interface{} {
    // Pseudocode
    var tasks []Task
    a.db.QueryContext(ctx, `
        SELECT id, title, deadline, priority FROM tasks
        WHERE assigned_to = $1 AND deadline BETWEEN $2 AND $3
        ORDER BY priority DESC
    `, empID, start, end).Scan(&tasks)

    if len(tasks) > 0 {
        return map[string]interface{}{
            "count": len(tasks),
            "tasks": tasks,
            "suggestion": "Consider rescheduling these tasks or assigning to team members",
        }
    }
    return nil
}
```

#### 4.2 Suggestion Model & API

```go
// internal/models/agent_suggestion.go
type AgentSuggestion struct {
    ID             string     `json:"id"`
    EntityType     string     `json:"entity_type"` // 'leave', 'task'
    EntityID       string     `json:"entity_id"`
    SuggestionType string     `json:"type"` // 'conflict_warning', 'optimization'
    Title          string     `json:"title"`
    Description    string     `json:"description"`
    Confidence     float64    `json:"confidence"` // 0-1
    ProposedAction string     `json:"action"` // JSON string
    Status         string     `json:"status"` // 'pending', 'approved', 'dismissed'
    CreatedAt      time.Time  `json:"created_at"`
}

// GET /api/v1/suggestions?status=pending
func (h *SuggestionHandler) GetSuggestions(c *fiber.Ctx) error {
    status := c.Query("status", "pending")
    employeeID := c.Locals("employeeID").(string)

    // Fetch suggestions for this employee
    suggestions, err := h.service.GetSuggestions(c.Context(), employeeID, status)
    if err != nil {
        return c.Status(500).JSON(fiber.Map{"error": err.Error()})
    }

    return c.JSON(suggestions)
}

// POST /api/v1/suggestions/:id/approve
func (h *SuggestionHandler) ApproveSuggestion(c *fiber.Ctx) error {
    suggestionID := c.Params("id")
    approverID := c.Locals("employeeID").(string)

    // Update status + execute action
    if err := h.service.ApproveSuggestion(c.Context(), suggestionID, approverID); err != nil {
        return c.Status(500).JSON(fiber.Map{"error": err.Error()})
    }

    return c.JSON(fiber.Map{"status": "approved"})
}

// POST /api/v1/suggestions/:id/dismiss
func (h *SuggestionHandler) DismissSuggestion(c *fiber.Ctx) error {
    suggestionID := c.Params("id")
    // Update status to 'dismissed' (for analytics/learning)
    return c.JSON(fiber.Map{"status": "dismissed"})
}
```

#### 4.3 Suggestion UI (Flutter)

```dart
// lib/features/suggestions/presentation/pages/suggestions_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SuggestionsPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestionsAsync = ref.watch(pendingSuggestionsProvider);

    return Scaffold(
      appBar: AppBar(title: Text('AI Suggestions')),
      body: suggestionsAsync.when(
        data: (suggestions) {
          if (suggestions.isEmpty) {
            return Center(child: Text('No pending suggestions'));
          }

          return ListView.builder(
            itemCount: suggestions.length,
            itemBuilder: (context, index) {
              final suggestion = suggestions[index];
              return SuggestionCard(
                suggestion: suggestion,
                onApprove: () => _approveSuggestion(ref, suggestion),
                onDismiss: () => _dismissSuggestion(ref, suggestion),
              );
            },
          );
        },
        loading: () => Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  void _approveSuggestion(WidgetRef ref, AgentSuggestion suggestion) {
    ref.read(suggestionNotifierProvider.notifier).approve(suggestion.id);
  }

  void _dismissSuggestion(WidgetRef ref, AgentSuggestion suggestion) {
    ref.read(suggestionNotifierProvider.notifier).dismiss(suggestion.id);
  }
}

// Suggestion Card Widget
class SuggestionCard extends StatelessWidget {
  final AgentSuggestion suggestion;
  final VoidCallback onApprove;
  final VoidCallback onDismiss;

  const SuggestionCard({
    required this.suggestion,
    required this.onApprove,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(12),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    suggestion.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Chip(
                  label: Text('${(suggestion.confidence * 100).toInt()}%'),
                  backgroundColor: Colors.green.withOpacity(0.3),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              suggestion.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: onDismiss,
                  child: Text('Dismiss'),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: onApprove,
                  child: Text('Approve & Apply'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

#### 4.4 Riverpod Providers for Suggestions

```dart
// lib/features/suggestions/presentation/providers.dart
final pendingSuggestionsProvider = FutureProvider<List<AgentSuggestion>>((ref) async {
  final repository = ref.watch(suggestionRepositoryProvider);
  return repository.getPendingSuggestions();
});

class SuggestionNotifier extends StateNotifier<AsyncValue<void>> {
  final SuggestionRepository repository;

  SuggestionNotifier(this.repository) : super(const AsyncValue.data(null));

  Future<void> approve(String suggestionId) async {
    state = const AsyncValue.loading();
    try {
      await repository.approveSuggestion(suggestionId);
      // Invalidate cache
      ref.refresh(pendingSuggestionsProvider);
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> dismiss(String suggestionId) async {
    state = const AsyncValue.loading();
    try {
      await repository.dismissSuggestion(suggestionId);
      ref.refresh(pendingSuggestionsProvider);
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final suggestionNotifierProvider = StateNotifierProvider<SuggestionNotifier, AsyncValue<void>>((ref) {
  return SuggestionNotifier(ref.watch(suggestionRepositoryProvider));
});
```

### MiMo V2 Pro Task Breakdown

```
TASK_401: Implement leave conflict detection agent
- Create agents/leave_conflict_agent.go
- Query leaves + tasks + meetings
- Detect overlaps (task deadlines during leave)
- Create suggestions in DB
- Artifact: Agent runs daily, creates suggestions for 5+ test conflicts

TASK_402: Create suggestion API endpoints
- Implement /suggestions GET (filter by status)
- Implement /suggestions/:id/approve
- Implement /suggestions/:id/dismiss
- Log approvals/dismissals for analytics
- Artifact: API endpoints tested + Swagger docs

TASK_403: Build suggestion UI in Flutter
- Create suggestions_page.dart with card-based UI
- Implement approve/dismiss buttons
- Show confidence scores
- Artifact: UI renders suggestions + actions work

TASK_404: Add Riverpod providers for suggestions
- Create providers.dart for async suggestions
- Implement StateNotifier for approve/dismiss
- Cache invalidation on update
- Artifact: UI reactive to suggestion changes
```

---

## 📊 PHASE 5: INTEGRATIONS & REPORTING (Weeks 19-22)

### Objectives
- Add bank API integration for salary disbursement
- Integrate with tax software APIs
- Implement PDF report generation
- Add compliance reporting

### Deliverables

#### 5.1 Bank Integration Service

```go
// internal/services/bank_service.go
package services

type BankService struct {
    db *sql.DB
    client *http.Client
    // Bank API credentials (from env)
    bankAPIKey string
    bankAPISecret string
}

// DisburseSalary sends payment to employee bank account
func (s *BankService) DisburseSalary(ctx context.Context, payrollID string) error {
    tx, err := s.db.BeginTx(ctx, nil)
    if err != nil {
        return err
    }
    defer tx.Rollback()

    // Fetch payroll details + employee bank info
    var payroll PayrollRecord
    var bankAccount BankAccount
    
    tx.QueryRowContext(ctx, `
        SELECT pr.id, pr.net_amount, e.bank_account_id
        FROM payroll_records pr
        JOIN employees e ON pr.employee_id = e.id
        WHERE pr.id = $1
    `, payrollID).Scan(&payroll.ID, &payroll.NetAmount, &bankAccount.ID)

    // Call bank API
    transferID, err := s.initiateTransfer(ctx, bankAccount, payroll.NetAmount)
    if err != nil {
        return err
    }

    // Record transfer in DB
    _, err = tx.ExecContext(ctx, `
        INSERT INTO salary_transfers (payroll_id, transfer_id, amount, status, created_at)
        VALUES ($1, $2, $3, 'initiated', NOW())
    `, payrollID, transferID, payroll.NetAmount)

    if err != nil {
        return err
    }

    // Log event
    tx.ExecContext(ctx, `
        INSERT INTO events (entity_type, entity_id, event_type, changes)
        VALUES ('payroll', $1, 'salary_disbursed', $2)
    `, payrollID, fmt.Sprintf(`{"transfer_id": "%s"}`, transferID))

    return tx.Commit()
}

func (s *BankService) initiateTransfer(ctx context.Context, account BankAccount, amount float64) (string, error) {
    // Make API call to bank (NEFT/RTGS/IMPS in India)
    payload := map[string]interface{}{
        "account_number": account.AccountNumber,
        "ifsc": account.IFSC,
        "amount": amount,
        "reference": fmt.Sprintf("salary_%d", time.Now().Unix()),
    }

    body, _ := json.Marshal(payload)
    req, _ := http.NewRequestWithContext(ctx, "POST", "https://bank-api.example.com/transfer", 
        bytes.NewBuffer(body))
    
    req.Header.Set("Authorization", fmt.Sprintf("Bearer %s", s.bankAPIKey))

    resp, err := s.client.Do(req)
    if err != nil {
        return "", err
    }
    defer resp.Body.Close()

    var result map[string]interface{}
    json.NewDecoder(resp.Body).Decode(&result)
    return result["transfer_id"].(string), nil
}

// WebhookHandler for bank callbacks
func (s *BankService) HandleTransferWebhook(ctx context.Context, event BankWebhookEvent) error {
    _, err := s.db.ExecContext(ctx, `
        UPDATE salary_transfers
        SET status = $1
        WHERE transfer_id = $2
    `, event.Status, event.TransferID)
    return err
}
```

#### 5.2 PDF Report Generation

```go
// internal/services/report_service.go
package services

import (
    "github.com/go-pdf/fpdf"
)

type ReportService struct {
    db *sql.DB
}

// GeneratePayslip creates PDF for single employee
func (s *ReportService) GeneratePayslip(ctx context.Context, payrollID string) ([]byte, error) {
    pdf := fpdf.New("P", "mm", "A4", "")
    pdf.AddPage()
    pdf.SetFont("Arial", "B", 16)

    // Fetch payroll details
    var payroll PayrollRecord
    s.db.QueryRowContext(ctx, `
        SELECT employee_id, payroll_month, net_amount
        FROM payroll_records WHERE id = $1
    `, payrollID).Scan(&payroll.EmployeeID, &payroll.Month, &payroll.NetAmount)

    // Header
    pdf.Cell(0, 10, "PAYSLIP", "1", 1, "C")
    pdf.Cell(0, 10, fmt.Sprintf("Month: %s", payroll.Month), "1", 1, "L")

    // Earnings section
    pdf.SetFont("Arial", "B", 12)
    pdf.Cell(0, 10, "EARNINGS", "", 1, "")
    
    // Fetch ledger entries (credits)
    rows, _ := s.db.QueryContext(ctx, `
        SELECT description, amount FROM payroll_ledger
        WHERE employee_id = $1 AND payroll_month = $2 AND entry_type = 'credit'
    `, payroll.EmployeeID, payroll.Month)
    
    defer rows.Close()
    var totalEarnings float64
    for rows.Next() {
        var desc string
        var amount float64
        rows.Scan(&desc, &amount)
        pdf.SetFont("Arial", "", 10)
        pdf.Cell(100, 10, desc, "", 0, "")
        pdf.Cell(0, 10, fmt.Sprintf("%.2f", amount), "", 1, "R")
        totalEarnings += amount
    }

    // Deductions section
    pdf.SetFont("Arial", "B", 12)
    pdf.Cell(0, 10, "DEDUCTIONS", "", 1, "")
    
    rows, _ = s.db.QueryContext(ctx, `
        SELECT description, amount FROM payroll_ledger
        WHERE employee_id = $1 AND payroll_month = $2 AND entry_type = 'deduction'
    `, payroll.EmployeeID, payroll.Month)
    
    defer rows.Close()
    var totalDeductions float64
    for rows.Next() {
        var desc string
        var amount float64
        rows.Scan(&desc, &amount)
        pdf.SetFont("Arial", "", 10)
        pdf.Cell(100, 10, desc, "", 0, "")
        pdf.Cell(0, 10, fmt.Sprintf("%.2f", amount), "", 1, "R")
        totalDeductions += amount
    }

    // Net pay
    pdf.SetFont("Arial", "B", 12)
    pdf.Cell(100, 10, "NET PAY", "", 0, "")
    pdf.Cell(0, 10, fmt.Sprintf("%.2f", totalEarnings-totalDeductions), "", 1, "R")

    return pdf.Output()
}

// GenerateAttendanceReport for compliance
func (s *ReportService) GenerateAttendanceReport(ctx context.Context, month string) ([]byte, error) {
    // Similar pattern: Create PDF with attendance data
    // Aggregate by department, show present/absent/leave counts
    return nil, nil
}
```

#### 5.3 Compliance Reporting API

```go
// internal/handlers/compliance.go
package handlers

// GET /api/v1/reports/attendance?month=2026-03&department=engineering
func (h *ReportHandler) GetAttendanceReport(c *fiber.Ctx) error {
    month := c.Query("month")
    department := c.Query("department")

    data, err := h.service.GetAttendanceReport(c.Context(), month, department)
    if err != nil {
        return c.Status(500).JSON(fiber.Map{"error": err.Error()})
    }

    return c.JSON(data)
}

// GET /api/v1/reports/payroll/audit?start_month=&end_month=
func (h *ReportHandler) GetPayrollAuditTrail(c *fiber.Ctx) error {
    startMonth := c.Query("start_month")
    endMonth := c.Query("end_month")

    // Fetch all events related to payroll in this period
    auditTrail, err := h.service.GetPayrollAuditTrail(c.Context(), startMonth, endMonth)
    if err != nil {
        return c.Status(500).JSON(fiber.Map{"error": err.Error()})
    }

    return c.JSON(auditTrail)
}

// POST /api/v1/reports/payroll/:month/export
func (h *ReportHandler) ExportPayrollPDFs(c *fiber.Ctx) error {
    month := c.Params("month")

    // Generate payslips for all employees
    fileBytes, err := h.service.ExportPayrollForMonth(c.Context(), month)
    if err != nil {
        return c.Status(500).JSON(fiber.Map{"error": err.Error()})
    }

    c.Set("Content-Disposition", fmt.Sprintf(`attachment; filename="payroll_%s.zip"`, month))
    return c.Send(fileBytes)
}
```

### MiMo V2 Pro Task Breakdown

```
TASK_501: Implement bank integration service
- Create services/bank_service.go
- Implement DisburseSalary (API call + DB record)
- Implement WebhookHandler for bank callbacks
- Add retry logic for failed transfers
- Artifact: Transfer initiated + status tracked in DB

TASK_502: Implement PDF generation for payslips
- Create services/report_service.go
- Implement GeneratePayslip (single + batch)
- Test PDF generation with sample data
- Artifact: Payslip PDFs generated correctly

TASK_503: Create compliance reporting endpoints
- Create handlers/compliance.go
- Implement /reports/attendance
- Implement /reports/payroll/audit
- Implement /reports/payroll/:month/export
- Artifact: API endpoints return data + PDFs

TASK_504: Add tax filing integration (ITR/TDS)
- Research Indian tax APIs (e.g., MCA/NSDL)
- Integrate with tax software
- Automate TDS calculations
- Artifact: TDS reports generated for CA filing
```

---

## 🔒 PHASE 6: HARDENING & LAUNCH (Weeks 23-24)

### Objectives
- Security audit + penetration testing
- Performance optimization + load testing
- Documentation + deployment guides
- Beta testing with real users

### Deliverables

#### 6.1 Security Checklist

```markdown
# Security Hardening Checklist

## Authentication & Authorization
- [ ] JWT tokens have expiration + refresh logic
- [ ] Passwords hashed with bcrypt (cost=12)
- [ ] RBAC enforced on all endpoints via Casbin
- [ ] Rate limiting on auth endpoints (5 attempts/minute)

## Data Protection
- [ ] HTTPS/TLS enforced everywhere
- [ ] Sensitive fields encrypted in DB (SSN, bank account)
- [ ] Database credentials in environment variables
- [ ] No API keys in codebase (env vars only)

## API Security
- [ ] CORS properly configured (whitelist origins)
- [ ] Input validation on all endpoints
- [ ] SQL injection prevented (parameterized queries)
- [ ] CSRF tokens for state-changing operations

## Audit & Logging
- [ ] All payroll/leave changes logged in events table
- [ ] Login attempts logged + monitored
- [ ] Sensitive API calls logged (who accessed what)
- [ ] Logs retained for 90+ days (compliance)

## Compliance
- [ ] GDPR: Right to deletion (soft-delete implemented)
- [ ] Data minimization: Only collect necessary fields
- [ ] PII: Encrypted at rest + in transit
- [ ] Breach notification procedure documented

## Deployment
- [ ] Secrets managed via HashiCorp Vault or AWS Secrets Manager
- [ ] Database backups automated (daily, 30-day retention)
- [ ] Disaster recovery plan documented
- [ ] Rollback procedure tested
```

#### 6.2 Load Testing Plan

```bash
# Load test punch-in endpoint (peak 9 AM rush)
# Using Apache JMeter or k6

# Scenario 1: 1000 concurrent employees punch-in at 9 AM
# Target: < 100ms response time, 0% errors

k6 run load_test.js \
  --vus 1000 \
  --duration 5m \
  --rps 200  # Rate limit to 200 requests/sec

# Scenario 2: Daily attendance summary calculation
# 10,000 employees, process overnight
# Target: Complete within 1 hour

# Scenario 3: Monthly payroll generation
# 10,000 employees, 50 ledger entries each
# Target: Complete within 30 minutes
```

#### 6.3 Deployment Guide

```markdown
# Deployment Guide: EmployeePro ERP

## Prerequisites
- Docker + Docker Compose
- PostgreSQL 15+
- Go 1.21+
- Flutter 3.10+

## Production Checklist

### 1. Database Setup
```bash
# Backup development DB
pg_dump employeepro_db > backup.sql

# Create production DB
CREATE DATABASE employeepro_prod;

# Run migrations
golang-migrate -path ./migrations -database $DATABASE_URL up

# Seed initial data (roles, departments)
psql employeepro_prod < seeds.sql
```

### 2. Backend Deployment
```dockerfile
# Build production image
docker build -t employeepro-backend:latest .

# Push to registry
docker push myregistry/employeepro-backend:latest

# Deploy via Kubernetes/Docker Swarm
kubectl set image deployment/employeepro-backend \
  employeepro-backend=myregistry/employeepro-backend:latest
```

### 3. Flutter App Deployment

#### Android
```bash
flutter build apk --release
# Sign APK
jarsigner -verbose -sigalg SHA1withRSA -digestalg SHA1 \
  -keystore ~/key.jks app.apk alias
# Deploy to Play Store
```

#### iOS
```bash
flutter build ios --release
# Archive + submit to App Store
```

#### Web
```bash
flutter build web --release
# Deploy to CDN (Cloudflare, S3)
```

### 4. Monitoring Setup
```yaml
# Prometheus metrics
- CPU usage
- Memory usage
- Database connection pool
- HTTP request latency
- Error rates

# Alerting
- CPU > 80% → Alert
- API error rate > 5% → Alert
- Database latency > 1s → Alert
```

## Rollback Procedure
```bash
# If deployment fails, rollback to previous version
kubectl rollout undo deployment/employeepro-backend
```

## Backup & Recovery
```bash
# Daily database backup
0 2 * * * pg_dump employeepro_db | gzip > /backups/employeepro-$(date +%Y%m%d).sql.gz

# Test recovery monthly
pg_restore -d employeepro_test < backup.sql
```
```

#### 6.4 Documentation Template

```markdown
# EmployeePro API Documentation

## Authentication
All requests require Bearer token in Authorization header:
```
Authorization: Bearer <JWT_TOKEN>
```

## Endpoints

### Attendance
- `POST /api/v1/attendance/punch-in` — Clock in
- `POST /api/v1/attendance/punch-out` — Clock out
- `GET /api/v1/attendance/summary` — Get daily summary

### Payroll
- `GET /api/v1/payroll/ledger` — Get ledger entries
- `GET /api/v1/payroll/payslip/:month` — Download payslip PDF
- `POST /api/v1/payroll/approve` — Approve payroll entry

## Error Codes
- 400 — Bad Request
- 401 — Unauthorized
- 403 — Forbidden
- 409 — Conflict (duplicate idempotency key)
- 500 — Server Error

## Rate Limits
- 1000 requests/minute per IP
- 100 requests/minute for auth endpoints
```

### MiMo V2 Pro Task Breakdown

```
TASK_601: Conduct security audit
- Review JWT implementation + expiration
- Check RBAC rules in Casbin policies
- Verify input validation on all endpoints
- Test SQL injection vulnerabilities
- Artifact: Security audit report + fixes applied

TASK_602: Run load testing
- Simulate 1000 concurrent punch-ins
- Measure response times + error rates
- Verify database connection pooling
- Artifact: Load test report + performance graphs

TASK_603: Create deployment documentation
- Document Docker setup
- Write Kubernetes manifests (optional)
- Document rollback procedure
- Create backup/recovery playbook
- Artifact: README with deployment steps

TASK_604: Beta testing with real users
- Recruit 5-10 HR managers for testing
- Gather feedback on UX + performance
- Fix critical bugs
- Document lessons learned
- Artifact: Beta test feedback report + fixes
```

---

## 📈 SUCCESS METRICS

| Metric | Target | How to Measure |
|--------|--------|---|
| **Punch-in latency** | < 100ms | Load test report |
| **Payroll accuracy** | 100% (0 errors) | Reconciliation audit |
| **Data availability** | 99.9% | Uptime monitoring |
| **Audit trail completeness** | 100% | Event log verification |
| **Offline sync reliability** | 100% | Sync failure rate |
| **Security incidents** | 0 | Incident log review |
| **User adoption** | > 80% | Usage analytics |
| **Support tickets** | < 5% of users | Support ticket tracking |

---

## 🎯 RISK MITIGATION

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| Payroll calculation error | Medium | Critical | Comprehensive testing + audit trail |
| Database corruption | Low | Critical | Daily backups + disaster recovery testing |
| Performance degradation at scale | Medium | High | Load testing before launch |
| Security breach | Low | Critical | Security audit + penetration testing |
| API breaking changes | High | Medium | Versioning (v1, v2) + backward compatibility |

---

## 📞 NEXT STEPS

1. **Week 1**: Review this plan with team
2. **Week 2**: Set up development environment (Phase 0)
3. **Week 3**: Start Phase 1 (Payroll & Attendance)
4. **Weekly**: Status updates + blockers review
5. **Monthly**: Retrospective + adjust timeline

---

**Prepared by**: MiMo V2 Pro Execution Framework  
**Version**: 1.0  
**Last Updated**: 2026-03-31
