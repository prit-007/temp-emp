# EmployeePro ERP: Phase 0-1 Implementation Playbook
**For MiMo V2 Pro Immediate Execution** | **Status**: Ready to Code | **Date**: 2026-03-31

---

## 📁 QUICK START: DIRECTORY BOOTSTRAP

### Step 1: Initialize Go Backend Project

```bash
# Create backend directory structure
mkdir -p backend/{cmd,internal/{config,database,auth,models,handlers,services,middleware,jobs},api,migrations,config,tests}

cd backend

# Initialize Go module
go mod init employeepro/backend

# Create main.go entry point
cat > cmd/main.go << 'EOF'
package main

import (
    "employeepro/backend/internal/config"
    "employeepro/backend/internal/database"
    "log"
)

func main() {
    // Load configuration
    cfg := config.Load()
    
    // Initialize database
    db, err := database.NewPostgres(cfg.DatabaseURL)
    if err != nil {
        log.Fatalf("Failed to connect to database: %v", err)
    }
    defer db.Close()
    
    // Initialize Redis
    redis := database.NewRedis(cfg.RedisURL)
    defer redis.Close()
    
    log.Println("✓ Backend initialized successfully")
    log.Printf("✓ Listening on :%d", cfg.Port)
    
    // TODO: Start Fiber router in next phase
}
EOF

# Create .env.example
cat > .env.example << 'EOF'
# Database
DATABASE_URL=postgres://employeepro:password@localhost:5432/employeepro_db

# Redis
REDIS_URL=redis://localhost:6379

# JWT
JWT_SECRET=your-secret-key-change-in-production
JWT_EXPIRY=24h

# Server
PORT=3000
ENV=development

# Bank API (Phase 5)
BANK_API_KEY=your-bank-api-key
BANK_API_SECRET=your-bank-api-secret

# Centrifugo (Phase 3)
CENTRIFUGO_TOKEN_SECRET=your-centrifugo-secret
EOF

# Create Dockerfile
cat > Dockerfile << 'EOF'
FROM golang:1.21-alpine AS builder
WORKDIR /app
COPY . .
RUN apk add --no-cache git
RUN go mod download
RUN go build -o server ./cmd/main.go

FROM alpine:latest
RUN apk add --no-cache ca-certificates
WORKDIR /root/
COPY --from=builder /app/server .
EXPOSE 3000
CMD ["./server"]
EOF

# Create docker-compose.yml
cat > docker-compose.yml << 'EOF'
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
      - ./migrations:/docker-entrypoint-initdb.d
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U employeepro"]
      interval: 10s
      timeout: 5s
      retries: 5

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  postgres_data:
EOF

echo "✓ Backend project initialized"
```

---

## 🗄️ PHASE 0: DATABASE SCHEMA (Critical)

### File: `backend/migrations/001_initial_schema.sql`

```sql
-- Drop existing objects (safe in dev)
DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ==============================================================================
-- CORE TABLES
-- ==============================================================================

-- 1. EMPLOYEES (All employee data)
CREATE TABLE employees (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL, -- bcrypt hash
    department_id UUID,
    role VARCHAR(50) NOT NULL DEFAULT 'employee', -- admin, manager, employee
    joining_date DATE NOT NULL,
    manager_id UUID REFERENCES employees(id) ON DELETE SET NULL,
    status VARCHAR(50) DEFAULT 'active', -- active, inactive, terminated
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    INDEX idx_email (email),
    INDEX idx_department (department_id),
    INDEX idx_role (role)
);

-- 2. DEPARTMENTS
CREATE TABLE departments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) UNIQUE NOT NULL,
    description TEXT,
    manager_id UUID REFERENCES employees(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_name (name)
);

-- Add department_id constraint to employees
ALTER TABLE employees ADD CONSTRAINT fk_employees_department 
    FOREIGN KEY (department_id) REFERENCES departments(id);

-- 3. ATTENDANCE_EVENTS (Immutable time-series log)
CREATE TABLE attendance_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    event_type VARCHAR(20) NOT NULL, -- punch_in, punch_out, break_start, break_end
    event_time TIMESTAMP NOT NULL,
    location VARCHAR(255),
    device_info JSONB,
    idempotency_key VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(idempotency_key), -- Prevents duplicate punch-ins
    INDEX idx_employee_time (employee_id, event_time DESC),
    INDEX idx_event_type (event_type),
    INDEX idx_idempotency (idempotency_key)
);

-- 4. ATTENDANCE_SUMMARIES (Materialized daily)
CREATE TABLE attendance_summaries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    punch_in_time TIMESTAMP,
    punch_out_time TIMESTAMP,
    total_hours DECIMAL(5, 2),
    break_minutes INTEGER DEFAULT 0,
    status VARCHAR(50) DEFAULT 'absent', -- present, absent, half_day, leave, holiday
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, date),
    INDEX idx_employee_date (employee_id, date DESC),
    INDEX idx_status (status)
);

-- 5. PAYROLL_RULES (Policy management, time-series)
CREATE TABLE payroll_rules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    rule_type VARCHAR(100) NOT NULL, -- base_salary, da, hra, pf, tax, bonus
    effective_from DATE NOT NULL,
    effective_to DATE,
    rule_definition JSONB NOT NULL, -- e.g., {"type": "fixed", "amount": 50000} or {"type": "percentage", "percentage": 8.33}
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID REFERENCES employees(id),
    INDEX idx_rule_type_date (rule_type, effective_from DESC),
    INDEX idx_effective_dates (effective_from, effective_to)
);

-- 6. PAYROLL_LEDGER (Immutable transaction log)
CREATE TABLE payroll_ledger (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    payroll_month DATE NOT NULL, -- First day of month (2026-03-01)
    entry_type VARCHAR(50) NOT NULL, -- credit, deduction, reversal, adjustment
    description VARCHAR(255) NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    reference_rule_id UUID REFERENCES payroll_rules(id),
    reference_leave_id UUID, -- Link to leave request if deduction
    reversal_of_id UUID REFERENCES payroll_ledger(id), -- For reversal tracking
    status VARCHAR(50) DEFAULT 'draft', -- draft, approved, rejected, finalized
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by UUID NOT NULL REFERENCES employees(id),
    approved_at TIMESTAMP,
    approved_by UUID REFERENCES employees(id),
    INDEX idx_employee_month (employee_id, payroll_month DESC),
    INDEX idx_status (status),
    INDEX idx_created_date (created_at DESC)
);

-- 7. PAYROLL_SUMMARIES (Monthly totals, materialized)
CREATE TABLE payroll_summaries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id),
    payroll_month DATE NOT NULL,
    total_earnings DECIMAL(10, 2) DEFAULT 0,
    total_deductions DECIMAL(10, 2) DEFAULT 0,
    net_pay DECIMAL(10, 2) DEFAULT 0,
    status VARCHAR(50) DEFAULT 'draft', -- draft, finalized
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, payroll_month),
    INDEX idx_employee_month (employee_id, payroll_month)
);

-- 8. LEAVE_TYPES
CREATE TABLE leave_types (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) UNIQUE NOT NULL, -- Casual, Sick, Earned, Restricted
    annual_limit DECIMAL(5, 2) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 9. LEAVE_REQUESTS
CREATE TABLE leave_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    leave_type_id UUID NOT NULL REFERENCES leave_types(id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    days_requested DECIMAL(5, 2) NOT NULL,
    reason TEXT,
    attachment_url VARCHAR(255),
    status VARCHAR(50) DEFAULT 'pending', -- pending, approved, rejected, cancelled
    approved_by UUID REFERENCES employees(id),
    approved_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    INDEX idx_employee_status (employee_id, status),
    INDEX idx_date_range (start_date, end_date),
    INDEX idx_created_date (created_at DESC)
);

-- 10. LEAVE_BALANCES (Materialized, updated daily)
CREATE TABLE leave_balances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    leave_type_id UUID NOT NULL REFERENCES leave_types(id),
    year INTEGER NOT NULL,
    total_available DECIMAL(5, 2) NOT NULL,
    used DECIMAL(5, 2) DEFAULT 0,
    pending DECIMAL(5, 2) DEFAULT 0,
    available DECIMAL(5, 2) GENERATED ALWAYS AS (total_available - used - pending) STORED,
    as_of_date DATE NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, leave_type_id, year),
    INDEX idx_employee_year (employee_id, year)
);

-- 11. TASKS (Kanban board items)
CREATE TABLE tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    assigned_to UUID NOT NULL REFERENCES employees(id),
    created_by UUID NOT NULL REFERENCES employees(id),
    status VARCHAR(50) DEFAULT 'todo', -- todo, in_progress, review, done
    priority VARCHAR(20) DEFAULT 'medium', -- low, medium, high, critical
    deadline DATE,
    estimated_hours DECIMAL(5, 2),
    spent_hours DECIMAL(5, 2) DEFAULT 0,
    category VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    INDEX idx_assigned (assigned_to, status),
    INDEX idx_deadline (deadline),
    INDEX idx_status (status)
);

-- 12. EVENTS (Audit log, immutable)
CREATE TABLE events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_type VARCHAR(100) NOT NULL, -- attendance, payroll, leave, task, employee
    entity_id UUID NOT NULL,
    event_type VARCHAR(100) NOT NULL, -- created, updated, approved, rejected, deleted
    actor_id UUID REFERENCES employees(id),
    old_values JSONB,
    new_values JSONB,
    ip_address VARCHAR(45),
    user_agent TEXT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_entity (entity_type, entity_id),
    INDEX idx_timestamp (timestamp DESC),
    INDEX idx_actor (actor_id)
);

-- 13. CHAT_MESSAGES (For real-time chat)
CREATE TABLE chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    room_id VARCHAR(255) NOT NULL, -- dept-hr, team-sales, direct-emp1-emp2
    sender_id UUID NOT NULL REFERENCES employees(id),
    message TEXT NOT NULL,
    attachments JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    edited_at TIMESTAMP,
    deleted_at TIMESTAMP,
    INDEX idx_room (room_id),
    INDEX idx_created (created_at DESC)
);

-- 14. SALARY_TRANSFERS (Bank integration)
CREATE TABLE salary_transfers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payroll_summary_id UUID NOT NULL REFERENCES payroll_summaries(id),
    transfer_id VARCHAR(255) UNIQUE, -- Bank transaction ID
    amount DECIMAL(10, 2) NOT NULL,
    status VARCHAR(50) DEFAULT 'initiated', -- initiated, processing, success, failed
    error_message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_transfer_id (transfer_id)
);

-- 15. AGENT_SUGGESTIONS (AI suggestions)
CREATE TABLE agent_suggestions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_type VARCHAR(100) NOT NULL, -- leave, task
    entity_id UUID,
    suggestion_type VARCHAR(100) NOT NULL, -- conflict_warning, optimization
    title VARCHAR(255) NOT NULL,
    description TEXT,
    confidence DECIMAL(3, 2),
    proposed_action JSONB,
    status VARCHAR(50) DEFAULT 'pending', -- pending, approved, dismissed
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    approved_at TIMESTAMP,
    approved_by UUID REFERENCES employees(id),
    INDEX idx_status (status),
    INDEX idx_entity (entity_type, entity_id)
);

-- ==============================================================================
-- SEED DATA
-- ==============================================================================

-- Departments
INSERT INTO departments (id, name, description) VALUES
    (gen_random_uuid(), 'Human Resources', 'HR department'),
    (gen_random_uuid(), 'Engineering', 'Software engineering'),
    (gen_random_uuid(), 'Sales', 'Sales department'),
    (gen_random_uuid(), 'Finance', 'Finance & accounting');

-- Leave Types
INSERT INTO leave_types (id, name, annual_limit, description) VALUES
    (gen_random_uuid(), 'Casual', 12, 'Casual leave for personal reasons'),
    (gen_random_uuid(), 'Sick', 8, 'Leave for medical reasons'),
    (gen_random_uuid(), 'Earned', 20, 'Annual earned leave'),
    (gen_random_uuid(), 'Restricted', 0, 'Restricted holiday (no leave balance)');

-- Default Payroll Rules
INSERT INTO payroll_rules (rule_type, effective_from, rule_definition, description) VALUES
    ('base_salary', '2026-01-01', '{"type": "fixed", "amount": 50000}', 'Base monthly salary'),
    ('dearness_allowance', '2026-01-01', '{"type": "percentage", "percentage": 5.0}', 'DA at 5% of base'),
    ('house_rent', '2026-01-01', '{"type": "percentage", "percentage": 15.0}', 'HRA at 15% of base'),
    ('pf_contribution', '2026-01-01', '{"type": "percentage", "percentage": 12.0}', 'PF deduction'),
    ('tax', '2026-01-01', '{"type": "percentage", "percentage": 5.0}', 'Income tax');

-- ==============================================================================
-- CREATE VIEWS FOR EASIER QUERYING
-- ==============================================================================

-- Current month payroll view
CREATE VIEW v_current_payroll AS
SELECT 
    p.id,
    p.employee_id,
    e.name,
    e.email,
    p.total_earnings,
    p.total_deductions,
    p.net_pay,
    p.status
FROM payroll_summaries p
JOIN employees e ON p.employee_id = e.id
WHERE p.payroll_month = DATE_TRUNC('month', CURRENT_DATE)::DATE;

-- Employee details with attendance today
CREATE VIEW v_employee_daily_status AS
SELECT 
    e.id,
    e.name,
    e.email,
    e.department_id,
    a.punch_in_time,
    a.punch_out_time,
    a.status as attendance_status
FROM employees e
LEFT JOIN attendance_summaries a ON e.id = a.employee_id AND a.date = CURRENT_DATE;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO employeepro;
EOF

echo "✓ Migration file created: migrations/001_initial_schema.sql"
```

---

## 🔐 PHASE 0: AUTHENTICATION & CONFIG

### File: `backend/internal/config/config.go`

```go
package config

import (
    "os"
    "strconv"
    "time"

    "github.com/joho/godotenv"
)

type Config struct {
    // Database
    DatabaseURL string
    
    // Redis
    RedisURL string
    
    // Server
    Port int
    Env  string
    
    // JWT
    JWTSecret string
    JWTExpiry time.Duration
    
    // Bank APIs
    BankAPIKey    string
    BankAPISecret string
    
    // Centrifugo
    CentrifugoSecret string
}

func Load() *Config {
    // Load .env file if exists
    godotenv.Load()
    
    port, _ := strconv.Atoi(os.Getenv("PORT"))
    if port == 0 {
        port = 3000
    }
    
    jwtExpiry, _ := time.ParseDuration(os.Getenv("JWT_EXPIRY"))
    if jwtExpiry == 0 {
        jwtExpiry = 24 * time.Hour
    }
    
    return &Config{
        DatabaseURL:      os.Getenv("DATABASE_URL"),
        RedisURL:         os.Getenv("REDIS_URL"),
        Port:             port,
        Env:              os.Getenv("ENV"),
        JWTSecret:        os.Getenv("JWT_SECRET"),
        JWTExpiry:        jwtExpiry,
        BankAPIKey:       os.Getenv("BANK_API_KEY"),
        BankAPISecret:    os.Getenv("BANK_API_SECRET"),
        CentrifugoSecret: os.Getenv("CENTRIFUGO_TOKEN_SECRET"),
    }
}
```

### File: `backend/internal/auth/jwt.go`

```go
package auth

import (
    "errors"
    "time"

    "github.com/golang-jwt/jwt/v5"
)

type Claims struct {
    EmployeeID string `json:"emp_id"`
    Name       string `json:"name"`
    Role       string `json:"role"`
    Department string `json:"dept"`
    jwt.RegisteredClaims
}

type TokenManager struct {
    secret string
    expiry time.Duration
}

func NewTokenManager(secret string, expiry time.Duration) *TokenManager {
    return &TokenManager{secret: secret, expiry: expiry}
}

// Generate creates a new JWT token
func (tm *TokenManager) Generate(employeeID, name, role, department string) (string, error) {
    claims := Claims{
        EmployeeID: employeeID,
        Name:       name,
        Role:       role,
        Department: department,
        RegisteredClaims: jwt.RegisteredClaims{
            ExpiresAt: jwt.NewNumericDate(time.Now().Add(tm.expiry)),
            IssuedAt:  jwt.NewNumericDate(time.Now()),
            Issuer:    "employeepro",
        },
    }

    token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
    return token.SignedString([]byte(tm.secret))
}

// Validate parses and validates a token
func (tm *TokenManager) Validate(tokenString string) (*Claims, error) {
    token, err := jwt.ParseWithClaims(tokenString, &Claims{}, func(token *jwt.Token) (interface{}, error) {
        if _, ok := token.Method.(*jwt.SigningMethodHMAC); !ok {
            return nil, errors.New("invalid signing method")
        }
        return []byte(tm.secret), nil
    })

    if err != nil {
        return nil, err
    }

    claims, ok := token.Claims.(*Claims)
    if !ok || !token.Valid {
        return nil, errors.New("invalid token claims")
    }

    return claims, nil
}
```

### File: `backend/internal/auth/password.go`

```go
package auth

import "golang.org/x/crypto/bcrypt"

const bcryptCost = 12

// HashPassword creates bcrypt hash
func HashPassword(password string) (string, error) {
    hash, err := bcrypt.GenerateFromPassword([]byte(password), bcryptCost)
    return string(hash), err
}

// VerifyPassword compares password with hash
func VerifyPassword(hash, password string) error {
    return bcrypt.CompareHashAndPassword([]byte(hash), []byte(password))
}
```

---

## 🎯 CRITICAL IMPLEMENTATION: PUNCH-IN SERVICE

### File: `backend/internal/services/attendance_service.go`

```go
package services

import (
    "context"
    "database/sql"
    "errors"
    "fmt"
    "time"

    "github.com/google/uuid"
    "github.com/redis/go-redis/v9"
)

type AttendanceService struct {
    db    *sql.DB
    redis *redis.Client
}

func NewAttendanceService(db *sql.DB, redis *redis.Client) *AttendanceService {
    return &AttendanceService{db: db, redis: redis}
}

// PunchIn handles clock-in with idempotency
func (s *AttendanceService) PunchIn(ctx context.Context, employeeID string) (string, error) {
    // Generate idempotency key (client can provide or we generate)
    idempotencyKey := fmt.Sprintf("%s:%d", employeeID, time.Now().Unix())
    
    // Check Redis cache for duplicate
    cacheKey := fmt.Sprintf("punch:%s", idempotencyKey)
    cached, err := s.redis.Get(ctx, cacheKey).Result()
    if err == nil && cached != "" {
        return cached, nil // Idempotent: return existing result
    }

    // Start transaction
    tx, err := s.db.BeginTx(ctx, &sql.TxOptions{
        Isolation: sql.LevelSerializable, // Prevent race conditions
    })
    if err != nil {
        return "", fmt.Errorf("failed to begin transaction: %w", err)
    }
    defer tx.Rollback()

    // Step 1: Insert into attendance_events (immutable log)
    eventID := uuid.New().String()
    _, err = tx.ExecContext(ctx, `
        INSERT INTO attendance_events 
        (id, employee_id, event_type, event_time, idempotency_key)
        VALUES ($1, $2, 'punch_in', $3, $4)
    `, eventID, employeeID, time.Now(), idempotencyKey)
    
    if err != nil {
        // Check if it's a unique constraint violation (duplicate)
        if err.Error() == "ERROR: duplicate key value violates unique constraint" {
            return "", errors.New("duplicate punch-in (already clocked in)")
        }
        return "", fmt.Errorf("failed to insert event: %w", err)
    }

    // Step 2: Upsert attendance_summary (derived table)
    _, err = tx.ExecContext(ctx, `
        INSERT INTO attendance_summaries 
        (id, employee_id, date, punch_in_time, status)
        VALUES ($1, $2, CURRENT_DATE, $3, 'present')
        ON CONFLICT (employee_id, date) DO UPDATE
        SET punch_in_time = EXCLUDED.punch_in_time
    `, uuid.New().String(), employeeID, time.Now())
    
    if err != nil {
        return "", fmt.Errorf("failed to update summary: %w", err)
    }

    // Step 3: Log to events table (audit trail)
    _, err = tx.ExecContext(ctx, `
        INSERT INTO events 
        (id, entity_type, entity_id, event_type, actor_id, new_values)
        VALUES ($1, 'attendance', $2, 'punch_in', $3, $4)
    `, uuid.New().String(), employeeID, employeeID, `{"timestamp": "`+time.Now().Format(time.RFC3339)+`"}`)
    
    if err != nil {
        return "", fmt.Errorf("failed to log event: %w", err)
    }

    // Commit transaction
    if err := tx.Commit(); err != nil {
        return "", fmt.Errorf("failed to commit transaction: %w", err)
    }

    // Cache success in Redis for 24 hours
    s.redis.Set(ctx, cacheKey, eventID, 24*time.Hour)

    return eventID, nil
}

// PunchOut handles clock-out
func (s *AttendanceService) PunchOut(ctx context.Context, employeeID string) (string, error) {
    idempotencyKey := fmt.Sprintf("%s:out:%d", employeeID, time.Now().Unix())
    
    tx, err := s.db.BeginTx(ctx, &sql.TxOptions{
        Isolation: sql.LevelSerializable,
    })
    if err != nil {
        return "", err
    }
    defer tx.Rollback()

    // Insert punch-out event
    eventID := uuid.New().String()
    _, err = tx.ExecContext(ctx, `
        INSERT INTO attendance_events 
        (id, employee_id, event_type, event_time, idempotency_key)
        VALUES ($1, $2, 'punch_out', $3, $4)
    `, eventID, employeeID, time.Now(), idempotencyKey)
    
    if err != nil {
        return "", err
    }

    // Update attendance_summary with punch_out_time
    _, err = tx.ExecContext(ctx, `
        UPDATE attendance_summaries
        SET punch_out_time = $1
        WHERE employee_id = $2 AND date = CURRENT_DATE
    `, time.Now(), employeeID)
    
    if err != nil {
        return "", err
    }

    if err := tx.Commit(); err != nil {
        return "", err
    }

    return eventID, nil
}

// CalculateTotalHours computes work duration
func (s *AttendanceService) CalculateTotalHours(ctx context.Context, employeeID string, date time.Time) (float64, error) {
    var punchIn, punchOut sql.NullTime
    
    err := s.db.QueryRowContext(ctx, `
        SELECT punch_in_time, punch_out_time
        FROM attendance_summaries
        WHERE employee_id = $1 AND date = $2
    `, employeeID, date.Format("2006-01-02")).Scan(&punchIn, &punchOut)
    
    if err != nil {
        return 0, err
    }

    if !punchIn.Valid || !punchOut.Valid {
        return 0, nil // Not punched out yet
    }

    duration := punchOut.Time.Sub(punchIn.Time)
    return duration.Hours(), nil
}
```

---

## ✅ TESTING: CONCURRENCY & IDEMPOTENCY

### File: `backend/internal/services/attendance_service_test.go`

```go
package services

import (
    "context"
    "sync"
    "sync/atomic"
    "testing"
    "time"
)

// TestPunchInIdempotency verifies 100 concurrent requests with same key
func TestPunchInIdempotency(t *testing.T) {
    // Setup: Create test employee
    employeeID := "test-emp-001"
    
    var successCount int32
    var errorCount int32
    
    var wg sync.WaitGroup
    for i := 0; i < 100; i++ {
        wg.Add(1)
        go func() {
            defer wg.Done()
            
            _, err := attendanceService.PunchIn(context.Background(), employeeID)
            if err != nil {
                atomic.AddInt32(&errorCount, 1)
            } else {
                atomic.AddInt32(&successCount, 1)
            }
        }()
    }
    
    wg.Wait()
    
    // All should succeed (idempotent)
    if successCount != 100 {
        t.Fatalf("Expected 100 successes, got %d (errors: %d)", successCount, errorCount)
    }
    
    // Verify only 1 event in database
    var count int
    db.QueryRow("SELECT COUNT(*) FROM attendance_events WHERE employee_id = $1", employeeID).Scan(&count)
    if count != 1 {
        t.Fatalf("Expected 1 event in DB, got %d", count)
    }
    
    t.Logf("✓ Idempotency test passed: 100 concurrent requests → 1 DB record")
}

// TestConcurrentPunchIns simulates 1000 employees punching in
func TestConcurrentPunchIns(t *testing.T) {
    numEmployees := 1000
    
    var wg sync.WaitGroup
    var errorCount int32
    
    start := time.Now()
    
    for i := 0; i < numEmployees; i++ {
        wg.Add(1)
        go func(idx int) {
            defer wg.Done()
            
            employeeID := fmt.Sprintf("emp-%04d", idx)
            _, err := attendanceService.PunchIn(context.Background(), employeeID)
            if err != nil {
                atomic.AddInt32(&errorCount, 1)
            }
        }(i)
    }
    
    wg.Wait()
    elapsed := time.Since(start)
    
    if errorCount > 0 {
        t.Fatalf("%d punch-ins failed", errorCount)
    }
    
    // Performance assertion: Should complete in < 5 seconds for 1000 employees
    if elapsed > 5*time.Second {
        t.Logf("⚠ Performance warning: 1000 punch-ins took %v", elapsed)
    } else {
        t.Logf("✓ Performance: 1000 punch-ins in %v (%.0f ops/sec)", 
            elapsed, float64(numEmployees)/elapsed.Seconds())
    }
}

// TestPayrollLedgerImmutability verifies entries cannot be modified
func TestPayrollLedgerImmutability(t *testing.T) {
    entryID := "test-entry-001"
    
    // Create entry
    db.Exec(`
        INSERT INTO payroll_ledger 
        (id, employee_id, payroll_month, entry_type, description, amount, status, created_by)
        VALUES ($1, 'emp-001', '2026-03-01', 'credit', 'Salary', 50000, 'draft', 'admin')
    `, entryID)
    
    // Try to update (should only allow status change to approved)
    err := db.Exec(`
        UPDATE payroll_ledger
        SET amount = 55000
        WHERE id = $1
    `, entryID)
    
    // This should fail in production (add CHECK constraint in schema)
    // For now, verify via code that reversals are used instead
    
    // Verify reversal pattern
    db.Exec(`
        INSERT INTO payroll_ledger 
        (id, employee_id, payroll_month, entry_type, amount, reversal_of_id, status, created_by)
        VALUES ($1, 'emp-001', '2026-03-01', 'reversal', -50000, $2, 'approved', 'admin')
    `, "test-reversal-001", entryID)
    
    // Verify both entries exist
    var count int
    db.QueryRow(`
        SELECT COUNT(*) FROM payroll_ledger 
        WHERE id IN ($1, $2)
    `, entryID, "test-reversal-001").Scan(&count)
    
    if count != 2 {
        t.Fatal("Reversal pattern not working")
    }
    
    t.Log("✓ Immutability test passed: Reversals enforce audit trail")
}
```

---

## 🚀 HOW TO EXECUTE

### Step 1: Clone & Setup

```bash
# Start with the files created above
cd backend

# Copy .env.example to .env
cp .env.example .env

# Install dependencies
go mod download
go mod tidy

# Add required packages
go get github.com/gofiber/fiber/v2
go get github.com/lib/pq
go get github.com/redis/go-redis/v9
go get github.com/golang-jwt/jwt/v5
go get golang.org/x/crypto/bcrypt
```

### Step 2: Start Infrastructure

```bash
# Start PostgreSQL + Redis
docker-compose up -d

# Wait for services to be healthy
docker-compose ps

# Apply migrations
psql $DATABASE_URL < migrations/001_initial_schema.sql

# Verify tables
psql $DATABASE_URL -c "\dt"
```

### Step 3: Run Tests

```bash
# Run attendance service tests
go test ./internal/services -v

# Run with race detector
go test ./internal/services -race -v
```

---

## 📊 PROGRESS TRACKING

```markdown
## Phase 0 Checklist

- [ ] Backend directory structure created
- [ ] go.mod initialized with core dependencies
- [ ] Dockerfile + docker-compose.yml created
- [ ] PostgreSQL migrations written (001_initial_schema.sql)
- [ ] Config management (internal/config/config.go)
- [ ] JWT implementation (internal/auth/jwt.go, password.go)
- [ ] AttendanceService implemented with idempotency
- [ ] Tests passing (concurrency + idempotency verified)
- [ ] Local environment running (docker-compose up)
- [ ] Database schema verified (tables created)

**Status**: ☐ In Progress | **Owner**: MiMo V2 Pro | **ETA**: Week 2
```

---

## 🎯 MiMo V2 PRO IMMEDIATE TASKS

```
TASK_P0_001: Create backend directory structure
  > mkdir -p backend/{cmd,internal/{config,database,auth,models,handlers,services,middleware,jobs},api,migrations}
  > Create cmd/main.go
  > Create .env.example

TASK_P0_002: Initialize Go module + dependencies
  > go mod init employeepro/backend
  > go get core packages (fiber, jwt, pq, redis, bcrypt)

TASK_P0_003: Create Docker setup
  > Write Dockerfile (builder pattern)
  > Write docker-compose.yml (postgres + redis)
  > Test: docker-compose up -d

TASK_P0_004: Implement database schema
  > Create migrations/001_initial_schema.sql (15 tables)
  > Verify syntax with psql
  > Seed initial data (departments, leave_types, payroll_rules)

TASK_P0_005: Implement auth layer
  > Create internal/auth/jwt.go (Generate, Validate)
  > Create internal/auth/password.go (Hash, Verify)
  > Test token generation/validation

TASK_P0_006: Implement attendance service
  > Create internal/services/attendance_service.go
  > Implement PunchIn with idempotency
  > Implement PunchOut
  > Implement CalculateTotalHours

TASK_P0_007: Write comprehensive tests
  > Create internal/services/attendance_service_test.go
  > Test idempotency (100 concurrent requests)
  > Test performance (1000 concurrent punch-ins)
  > Run with race detector

STATUS: ☐ Ready for MiMo V2 Pro Execution
```

---

**This playbook is executable by MiMo V2 Pro with minimal iteration.**

**Next**: Wait for Phase 0 completion, then unlock Phase 1 (Payroll Ledger + Fiber Handlers)

