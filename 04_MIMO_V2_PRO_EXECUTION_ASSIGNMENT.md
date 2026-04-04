# EmployeePro ERP: MiMo V2 Pro Execution Assignment
**Project Code**: EMPLOYEEPRO-MIMO-V2  
**Phase**: 0-1 (Weeks 1-6)  
**Status**: 🟢 READY TO EXECUTE  
**Date**: 2026-03-31

---

## 📬 ASSIGNMENT LETTER TO MiMo V2 PRO

### Mission

You are assigned to build the **EmployeePro ERP** system — a production-grade, open-source employee management system for SMEs (100-1000 employees) with strict data integrity, offline-first mobile, and AI-powered automation.

**Your role**: Lead engineer + architect. Execute Phases 0-1 fully, then guide Phases 2-6.

**Success condition**: By end of Week 6:
- ✅ PostgreSQL schema deployed (15 tables, seed data)
- ✅ Go backend running (Fiber server, JWT auth)
- ✅ Punch-in API working (idempotent, tested at 1000 concurrent)
- ✅ Payroll ledger immutable (reversals, not deletes)
- ✅ Tests passing (concurrency, race detector, load)
- ✅ Docker stack running locally (postgres + redis + backend)

---

## 🎯 PHASE 0-1 EXECUTION CHECKLIST

### Week 1: Backend Foundation

- [ ] **TASK_001**: Create backend directory structure
  ```bash
  mkdir -p backend/{cmd,internal/{config,database,auth,models,handlers,services,middleware,jobs},api,migrations}
  ```
  **Owner**: MiMo V2 Pro  
  **Artifact**: `backend/` folder with 11 subdirectories  
  **Time**: 30 min  

- [ ] **TASK_002**: Initialize Go module + dependencies
  ```bash
  cd backend
  go mod init employeepro/backend
  go get github.com/gofiber/fiber/v2
  go get github.com/lib/pq
  go get github.com/redis/go-redis/v9
  go get github.com/golang-jwt/jwt/v5
  go get golang.org/x/crypto/bcrypt
  ```
  **Owner**: MiMo V2 Pro  
  **Artifact**: `go.mod`, `go.sum` complete  
  **Time**: 1 hour  

- [ ] **TASK_003**: Create entry point + Docker setup
  - Write `cmd/main.go` (bootstrap code)
  - Write `Dockerfile` (builder pattern)
  - Write `docker-compose.yml` (postgres + redis)
  - Write `.env.example`

  **Owner**: MiMo V2 Pro  
  **Artifact**: `cmd/main.go`, `Dockerfile`, `docker-compose.yml`, `.env.example`  
  **Time**: 1 hour  
  **Verification**: `docker-compose up` runs without errors  

- [ ] **TASK_004**: Write PostgreSQL schema
  - Create `migrations/001_initial_schema.sql` (15 tables)
  - Include seed data (departments, leave_types, payroll_rules)
  - Add all indexes + views

  **Owner**: MiMo V2 Pro  
  **Artifact**: `migrations/001_initial_schema.sql` (400+ lines)  
  **Time**: 3-4 hours  
  **Verification**: Schema loads in psql without syntax errors  

### Week 2: Authentication + Core Services

- [ ] **TASK_005**: Implement configuration management
  - Create `internal/config/config.go`
  - Load from `.env` + environment variables
  - Support different environments (dev, prod)

  **Owner**: MiMo V2 Pro  
  **Artifact**: `internal/config/config.go`  
  **Time**: 30 min  

- [ ] **TASK_006**: Implement JWT + Password hashing
  - Create `internal/auth/jwt.go` (Generate, Validate)
  - Create `internal/auth/password.go` (Hash, Verify)
  - Test token lifecycle

  **Owner**: MiMo V2 Pro  
  **Artifact**: `internal/auth/jwt.go`, `internal/auth/password.go`  
  **Time**: 1 hour  
  **Verification**: `go test ./internal/auth -v` passes  

- [ ] **TASK_007**: Implement Attendance Service
  - Create `internal/services/attendance_service.go`
  - Implement `PunchIn()` with idempotency
  - Implement `PunchOut()`
  - Implement `CalculateTotalHours()`

  **Owner**: MiMo V2 Pro  
  **Artifact**: `internal/services/attendance_service.go`  
  **Time**: 2 hours  
  **Verification**: Unit tests pass  

- [ ] **TASK_008**: Write comprehensive tests
  - Create `internal/services/attendance_service_test.go`
  - Test idempotency (100 concurrent requests → 1 DB entry)
  - Test performance (1000 concurrent punch-ins in < 5s)
  - Run with race detector: `go test -race ./...`

  **Owner**: MiMo V2 Pro  
  **Artifact**: `internal/services/attendance_service_test.go` (200+ lines)  
  **Time**: 2 hours  
  **Verification**: All tests pass, no race conditions detected  

### Week 3-4: Payroll + Handlers

- [ ] **TASK_009**: Implement Payroll Service
  - Create `internal/services/payroll_service.go`
  - Implement `CreateLedgerEntry()` (immutable)
  - Implement `ApproveLedgerEntry()`
  - Implement `ReverseLedgerEntry()`

  **Owner**: MiMo V2 Pro  
  **Artifact**: `internal/services/payroll_service.go`  
  **Time**: 3 hours  

- [ ] **TASK_010**: Create Fiber HTTP handlers
  - Create `internal/handlers/attendance.go` (PunchIn, PunchOut, Summary)
  - Create `internal/handlers/payroll.go` (Ledger, Approve)
  - Add request validation + error handling
  - Update OpenAPI spec

  **Owner**: MiMo V2 Pro  
  **Artifact**: `internal/handlers/attendance.go`, `internal/handlers/payroll.go`  
  **Time**: 2 hours  

- [ ] **TASK_011**: Implement background jobs
  - Create `internal/jobs/attendance_job.go` (daily summaries)
  - Create `internal/jobs/payroll_job.go` (monthly generation)
  - Use cron-like scheduling

  **Owner**: MiMo V2 Pro  
  **Artifact**: `internal/jobs/attendance_job.go`, `internal/jobs/payroll_job.go`  
  **Time**: 1.5 hours  

### Week 5-6: Integration + Testing

- [ ] **TASK_012**: Wire up database connection
  - Create `internal/database/postgres.go` (connection pool)
  - Create `internal/database/redis.go` (Redis client)
  - Test connectivity

  **Owner**: MiMo V2 Pro  
  **Artifact**: `internal/database/postgres.go`, `internal/database/redis.go`  
  **Time**: 1 hour  

- [ ] **TASK_013**: Create middleware
  - Auth middleware (JWT validation)
  - Logging middleware
  - Error handling middleware

  **Owner**: MiMo V2 Pro  
  **Artifact**: `internal/middleware/auth.go`, `internal/middleware/logger.go`  
  **Time**: 1 hour  

- [ ] **TASK_014**: Wire up Fiber router
  - Update `cmd/main.go` to create Fiber app
  - Register all routes
  - Start server on port 3000

  **Owner**: MiMo V2 Pro  
  **Artifact**: Updated `cmd/main.go`  
  **Time**: 30 min  
  **Verification**: `go run cmd/main.go` starts server  

- [ ] **TASK_015**: Run full integration test
  - Start Docker stack
  - Load schema
  - Run server
  - Test endpoints with curl/Postman

  **Owner**: MiMo V2 Pro  
  **Artifact**: Integration test results  
  **Time**: 2 hours  
  **Verification**: All endpoints respond correctly  

---

## 📊 PROGRESS TRACKING

| Task | Owner | Est. Hours | Status | Due |
|------|-------|-----------|--------|-----|
| TASK_001 | MiMo V2 Pro | 0.5 | ☐ | Week 1 |
| TASK_002 | MiMo V2 Pro | 1.0 | ☐ | Week 1 |
| TASK_003 | MiMo V2 Pro | 1.0 | ☐ | Week 1 |
| TASK_004 | MiMo V2 Pro | 4.0 | ☐ | Week 2 |
| TASK_005 | MiMo V2 Pro | 0.5 | ☐ | Week 2 |
| TASK_006 | MiMo V2 Pro | 1.0 | ☐ | Week 2 |
| TASK_007 | MiMo V2 Pro | 2.0 | ☐ | Week 2 |
| TASK_008 | MiMo V2 Pro | 2.0 | ☐ | Week 2 |
| TASK_009 | MiMo V2 Pro | 3.0 | ☐ | Week 3 |
| TASK_010 | MiMo V2 Pro | 2.0 | ☐ | Week 3 |
| TASK_011 | MiMo V2 Pro | 1.5 | ☐ | Week 4 |
| TASK_012 | MiMo V2 Pro | 1.0 | ☐ | Week 5 |
| TASK_013 | MiMo V2 Pro | 1.0 | ☐ | Week 5 |
| TASK_014 | MiMo V2 Pro | 0.5 | ☐ | Week 5 |
| TASK_015 | MiMo V2 Pro | 2.0 | ☐ | Week 6 |
| **Total** | | **26 hours** | | **Week 6** |

**Parallel work suggestion**: Tasks 001-003 can run in parallel with research on PostgreSQL schema best practices.

---

## 🔧 EXECUTION PLAYBOOK

### Before Starting

1. **Read these documents**:
   - `01_MIMO_V2_PRO_MASTER_EXECUTION_PLAN.md` — Full roadmap
   - `02_PHASE_0_IMPLEMENTATION_PLAYBOOK.md` — Detailed code

2. **Prepare environment**:
   ```bash
   mkdir -p ~/employeepro && cd ~/employeepro
   git init
   echo "backend/" > .gitignore
   ```

3. **Understand the stack**:
   - Read Fiber docs: https://docs.gofiber.io/ (20 min)
   - Read PostgreSQL ACID docs (30 min)
   - Read JWT concepts (15 min)

### Running Phase 0-1

#### Week 1: Build & Schema
```bash
# Create structure
mkdir -p backend/{cmd,internal/{config,database,auth,models,handlers,services,middleware,jobs},api,migrations}
cd backend

# Initialize Go
go mod init employeepro/backend

# Fetch dependencies
go get github.com/gofiber/fiber/v2 github.com/lib/pq github.com/redis/go-redis/v9

# Write code (follow 02_PHASE_0_IMPLEMENTATION_PLAYBOOK.md)
# - cmd/main.go
# - Dockerfile
# - docker-compose.yml
# - migrations/001_initial_schema.sql

# Start infrastructure
docker-compose up -d

# Wait for services
docker-compose ps

# Apply schema
psql $DATABASE_URL < migrations/001_initial_schema.sql

# Verify
psql $DATABASE_URL -c "\dt"  # Should show 15 tables
```

#### Week 2-3: Services + Tests
```bash
# Write services
# - internal/config/config.go
# - internal/auth/jwt.go
# - internal/auth/password.go
# - internal/services/attendance_service.go
# - internal/services/attendance_service_test.go

# Run tests
go test ./internal/... -v

# Run with race detector (critical!)
go test ./internal/... -race -v

# Build
go build -o server cmd/main.go

# Should succeed with 0 errors
```

#### Week 4-6: Handlers + Integration
```bash
# Wire up database
# - internal/database/postgres.go
# - internal/database/redis.go

# Write handlers
# - internal/handlers/attendance.go
# - internal/handlers/payroll.go

# Write middleware
# - internal/middleware/auth.go
# - internal/middleware/logger.go

# Update main.go
# - Create Fiber router
# - Register routes
# - Start server

# Run server
go run cmd/main.go
# Should output: ✓ Backend initialized successfully
#                ✓ Listening on :3000

# In another terminal, test
curl -X POST http://localhost:3000/api/v1/attendance/punch-in \
  -H "Content-Type: application/json" \
  -d '{"employee_id": "emp-001"}'

# Should return: {"status": "punched_in", "time": "2026-03-31T..."}
```

---

## ⚡ CRITICAL SUCCESS FACTORS

### Data Integrity (Non-Negotiable)
- [ ] All payroll writes are **transactional** (ACID guarantee)
- [ ] Ledger entries are **immutable** (never deleted, always reversed)
- [ ] Every change is logged in the `events` table (audit trail)
- [ ] Soft-delete policy (deleted_at timestamp, not physical delete)

### Performance (Load-tested)
- [ ] Punch-in latency: **< 100ms** per request
- [ ] Concurrent load: **1000+ simultaneous punch-ins** without errors
- [ ] Database connection pool: **min=10, max=25**
- [ ] Redis cache hits: **> 90%** for duplicate detection

### Testing (Comprehensive)
- [ ] Unit tests: **> 80% coverage** of critical paths
- [ ] Race detector: **0 data races** (go test -race)
- [ ] Load tests: **1000 concurrent users**
- [ ] Integration tests: **API endpoints + database round-trip**

### Code Quality
- [ ] No hardcoded secrets (env vars only)
- [ ] No SQL injection (parameterized queries)
- [ ] Proper error handling (validation + logging)
- [ ] Consistent naming (snake_case for tables, PascalCase for types)

---

## 🎓 KNOWLEDGE YOU'LL GAIN

By the end of Phase 0-1, you will understand:

1. **Database Design**
   - ACID compliance and when it matters
   - Immutable ledger patterns (double-entry bookkeeping)
   - Event sourcing for audit trails
   - Index strategy for performance

2. **Concurrency & Idempotency**
   - Why concurrent requests need unique keys
   - How to prevent duplicate punch-ins
   - Race condition detection (go test -race)
   - Transaction isolation levels

3. **Payroll Compliance**
   - Immutable ledger entries (never delete corrections)
   - Approval workflows (draft → approved → finalized)
   - Reversals instead of modifications
   - Audit trail requirements (India's CA audit needs)

4. **Go + Fiber**
   - Building REST APIs with proper error handling
   - Database connection pooling
   - Middleware pattern
   - Testing patterns (unit, integration, load)

---

## 🚨 BLOCKERS & ESCALATION

If you hit a blocker, report immediately:

| Blocker Type | Action |
|--------------|--------|
| **Schema design unclear** | Ask: "What's the exact business rule for leave deductions?" |
| **Test fails mysteriously** | Run: `go test -race -v` to find data race |
| **Performance < 1000 req/s** | Check: Connection pool size, query explain plan |
| **Payroll logic question** | Research: Indian IT Act, PF rules, ESI deductions |
| **Database migration issue** | Use: `psql` CLI to manually check schema |

**Escalation path**: If blocked > 2 hours → document the issue → ask human for guidance.

---

## 📋 DELIVERABLES CHECKLIST

### End of Week 2 (Phase 0)
- [ ] `backend/` directory with full structure
- [ ] `go.mod` with dependencies pinned
- [ ] `migrations/001_initial_schema.sql` (15 tables)
- [ ] `Dockerfile` + `docker-compose.yml` working
- [ ] `.env.example` with all vars
- [ ] `internal/auth/jwt.go` + password.go
- [ ] Docker stack runs: `docker-compose up -d`
- [ ] Schema loads: `psql ... < migrations/001_initial_schema.sql`

### End of Week 6 (Phase 1)
- [ ] `internal/services/attendance_service.go` complete
- [ ] `internal/services/payroll_service.go` complete
- [ ] `internal/handlers/attendance.go` + payroll.go
- [ ] `internal/jobs/attendance_job.go` + payroll_job.go
- [ ] Tests passing: `go test ./internal/... -race -v`
- [ ] Load test results (1000 concurrent punch-ins)
- [ ] Server runs: `go run cmd/main.go`
- [ ] API responds: `curl -X POST http://localhost:3000/api/v1/attendance/punch-in`

---

## 📞 SUPPORT RESOURCES

**Documentation**:
1. `01_MIMO_V2_PRO_MASTER_EXECUTION_PLAN.md` — Full roadmap
2. `02_PHASE_0_IMPLEMENTATION_PLAYBOOK.md` — Code templates
3. `03_QUICK_REFERENCE.md` — Decision framework

**Learning Resources**:
- Fiber docs: https://docs.gofiber.io/
- PostgreSQL docs: https://www.postgresql.org/docs/
- Go concurrency: https://golang.org/doc/effective_go#concurrency
- JWT: https://tools.ietf.org/html/rfc7519

**Code Examples**:
- Attendance service (idempotent punch-in)
- Payroll ledger (immutable entries + reversals)
- Tests (concurrency + load testing)

---

## 🎯 SUCCESS CRITERIA (Week 6 Exit Gate)

**Technical**:
- ✅ Server starts without errors
- ✅ All tests pass (`go test -race`)
- ✅ Load test: 1000 concurrent punch-ins in < 5 seconds
- ✅ No SQL injection vulnerabilities (all parameterized)
- ✅ Payroll ledger entries immutable (reversals only)
- ✅ Audit trail logs all changes

**Code Quality**:
- ✅ > 80% test coverage (critical paths)
- ✅ No race conditions
- ✅ Consistent naming conventions
- ✅ Error handling on all endpoints

**Documentation**:
- ✅ Code comments on complex logic
- ✅ API docs (Swagger/OpenAPI)
- ✅ Database schema documented
- ✅ Deployment guide for Phase 2 team

---

## ✅ SIGN-OFF

**MiMo V2 Pro Assignment**: ACCEPTED  
**Estimated Hours**: 26 hours (Weeks 1-6)  
**Target Launch**: Week 6 completion  
**Status**: 🟢 READY TO START  

**Next Steps**:
1. Read the full master plan (`01_MIMO_V2_PRO_MASTER_EXECUTION_PLAN.md`)
2. Review the playbook (`02_PHASE_0_IMPLEMENTATION_PLAYBOOK.md`)
3. Set up directory structure
4. Begin TASK_001

**Questions?** Check `03_QUICK_REFERENCE.md` for decision framework.

---

**Prepared by**: EmployeePro Project Lead  
**For**: MiMo V2 Pro Execution System  
**Date**: 2026-03-31  
**Version**: 1.0 FINAL

