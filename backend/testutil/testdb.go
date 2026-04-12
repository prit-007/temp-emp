package testutil

import (
	"database/sql"
	"os"
	"testing"

	"github.com/doug-martin/goqu/v9"
	_ "modernc.org/sqlite"
)

func SetupTestDB(t *testing.T) (*goqu.Database, func()) {
	t.Helper()

	tmpFile, err := os.CreateTemp("", "employeepro_test_*.db")
	if err != nil {
		t.Fatalf("failed to create temp db file: %v", err)
	}
	_ = tmpFile.Close()

	sqlDB, err := sql.Open("sqlite", tmpFile.Name()+"?_foreign_keys=on&_time_format=sqlite&_loc=UTC")
	if err != nil {
		_ = os.Remove(tmpFile.Name())
		t.Fatalf("failed to open sqlite: %v", err)
	}
	sqlDB.SetMaxOpenConns(1)
	sqlDB.SetMaxIdleConns(1)

	db := goqu.New("postgres", sqlDB)

	err = runMigrations(db)
	if err != nil {
		_ = sqlDB.Close()
		_ = os.Remove(tmpFile.Name())
		t.Fatalf("failed to run migrations: %v", err)
	}

	cleanup := func() {
		_ = sqlDB.Close()
		_ = os.Remove(tmpFile.Name())
	}

	return db, cleanup
}

func runMigrations(db *goqu.Database) error {
	schema := `
CREATE TABLE IF NOT EXISTS employees (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT,
    password_hash TEXT NOT NULL,
    department_id TEXT,
    role TEXT NOT NULL DEFAULT 'employee',
    joining_date TEXT NOT NULL,
    manager_id TEXT,
    status TEXT DEFAULT 'active',
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TEXT,
    company_id TEXT,
    branch_id TEXT,
    shift_id TEXT,
    employee_code TEXT,
    date_of_birth TEXT,
    gender TEXT,
    emergency_contact_name TEXT,
    emergency_contact_phone TEXT,
    employment_type TEXT DEFAULT 'full_time',
    hourly_rate REAL
);

CREATE TABLE IF NOT EXISTS companies (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    slug TEXT UNIQUE NOT NULL,
    description TEXT,
    owner_id TEXT NOT NULL,
    status TEXT DEFAULT 'active',
    settings TEXT DEFAULT '{}',
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TEXT
);

CREATE TABLE IF NOT EXISTS company_members (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL,
    employee_id TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'employee',
    status TEXT DEFAULT 'active',
    joined_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    left_at TEXT,
    UNIQUE(company_id, employee_id)
);

CREATE TABLE IF NOT EXISTS company_settings (
    id TEXT PRIMARY KEY,
    company_id TEXT UNIQUE NOT NULL,
    industry TEXT NOT NULL,
    company_size TEXT NOT NULL DEFAULT 'small',
    timezone TEXT DEFAULT 'UTC',
    currency TEXT DEFAULT 'USD',
    fiscal_year_start TEXT DEFAULT '01-01',
    week_start_day TEXT DEFAULT 'monday',
    default_language TEXT DEFAULT 'en',
    attendance_policy TEXT DEFAULT '{}',
    payroll_config TEXT DEFAULT '{}',
    features TEXT DEFAULT '{}',
    geofence_mode TEXT DEFAULT 'strict',
    geofence_radius INTEGER DEFAULT 500,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS shifts (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL,
    name TEXT NOT NULL,
    code TEXT NOT NULL,
    start_time TEXT NOT NULL,
    end_time TEXT NOT NULL,
    grace_period_minutes INTEGER DEFAULT 15,
    is_active INTEGER DEFAULT 1,
    color TEXT DEFAULT '#3B82F6',
    description TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS employee_shifts (
    id TEXT PRIMARY KEY,
    employee_id TEXT NOT NULL,
    shift_id TEXT NOT NULL,
    effective_from TEXT NOT NULL,
    effective_to TEXT,
    is_recurring INTEGER DEFAULT 1,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, shift_id, effective_from)
);

CREATE TABLE IF NOT EXISTS overtime_records (
    id TEXT PRIMARY KEY,
    employee_id TEXT NOT NULL,
    company_id TEXT NOT NULL,
    date TEXT NOT NULL,
    hours REAL NOT NULL,
    type TEXT DEFAULT 'regular',
    rate_multiplier REAL DEFAULT 1.5,
    approved_by TEXT,
    status TEXT DEFAULT 'pending',
    notes TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS branches (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL,
    name TEXT NOT NULL,
    code TEXT,
    address TEXT,
    city TEXT,
    state TEXT,
    country TEXT,
    postal_code TEXT,
    phone TEXT,
    email TEXT,
    manager_id TEXT,
    latitude REAL,
    longitude REAL,
    radius_meters REAL DEFAULT 100,
    is_headquarters INTEGER DEFAULT 0,
    is_active INTEGER DEFAULT 1,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS tasks (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT,
    assigned_to TEXT NOT NULL,
    created_by TEXT NOT NULL,
    status TEXT DEFAULT 'todo',
    priority TEXT DEFAULT 'medium',
    deadline TEXT,
    estimated_hours REAL,
    spent_hours REAL DEFAULT 0,
    category TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TEXT,
    company_id TEXT,
    project_id TEXT
);

CREATE TABLE IF NOT EXISTS attendance_events (
    id TEXT PRIMARY KEY,
    employee_id TEXT NOT NULL,
    event_type TEXT NOT NULL,
    event_time TEXT NOT NULL,
    location TEXT,
    device_info TEXT,
    idempotency_key TEXT UNIQUE,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    company_id TEXT
);

CREATE TABLE IF NOT EXISTS attendance_summaries (
    id TEXT PRIMARY KEY,
    employee_id TEXT NOT NULL,
    date TEXT NOT NULL,
    punch_in_time TEXT,
    punch_out_time TEXT,
    total_hours REAL,
    break_minutes INTEGER DEFAULT 0,
    status TEXT,
    notes TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    company_id TEXT,
    UNIQUE(employee_id, date)
);

CREATE TABLE IF NOT EXISTS leave_types (
    id TEXT PRIMARY KEY,
    name TEXT UNIQUE NOT NULL,
    annual_limit REAL NOT NULL,
    description TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    company_id TEXT
);

CREATE TABLE IF NOT EXISTS leave_requests (
    id TEXT PRIMARY KEY,
    employee_id TEXT NOT NULL,
    leave_type_id TEXT NOT NULL,
    start_date TEXT NOT NULL,
    end_date TEXT NOT NULL,
    days_requested REAL NOT NULL,
    reason TEXT,
    attachment_url TEXT,
    status TEXT DEFAULT 'pending',
    approved_by TEXT,
    approved_at TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TEXT,
    company_id TEXT
);

CREATE TABLE IF NOT EXISTS leave_balances (
    id TEXT PRIMARY KEY,
    employee_id TEXT NOT NULL,
    leave_type_id TEXT NOT NULL,
    year INTEGER NOT NULL,
    total_available REAL NOT NULL,
    used REAL DEFAULT 0,
    pending REAL DEFAULT 0,
    available REAL DEFAULT 0,
    as_of_date TEXT NOT NULL,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    company_id TEXT,
    UNIQUE(employee_id, leave_type_id, year)
);

CREATE TABLE IF NOT EXISTS location_tracking (
    id TEXT PRIMARY KEY,
    employee_id TEXT NOT NULL,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL,
    accuracy REAL,
    timestamp TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    company_id TEXT
);

CREATE TABLE IF NOT EXISTS payroll_ledger (
    id TEXT PRIMARY KEY,
    employee_id TEXT NOT NULL,
    payroll_month TEXT NOT NULL,
    entry_type TEXT NOT NULL,
    description TEXT NOT NULL,
    amount REAL NOT NULL,
    reference_rule_id TEXT,
    reference_leave_id TEXT,
    reversal_of_id TEXT,
    status TEXT DEFAULT 'draft',
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by TEXT NOT NULL,
    approved_at TEXT,
    approved_by TEXT,
    company_id TEXT
);

CREATE TABLE IF NOT EXISTS payroll_rules (
    id TEXT PRIMARY KEY,
    rule_type TEXT NOT NULL,
    effective_from TEXT NOT NULL,
    effective_to TEXT,
    rule_definition TEXT NOT NULL,
    description TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by TEXT,
    company_id TEXT
);

CREATE TABLE IF NOT EXISTS password_resets (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    token TEXT UNIQUE NOT NULL,
    expires_at TEXT NOT NULL,
    used INTEGER DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS departments (
    id TEXT PRIMARY KEY,
    name TEXT UNIQUE NOT NULL,
    description TEXT,
    manager_id TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    company_id TEXT
);

CREATE TABLE IF NOT EXISTS calendar_events (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    event_type TEXT NOT NULL DEFAULT 'general',
    start_date TEXT NOT NULL,
    end_date TEXT,
    is_all_day INTEGER DEFAULT 1,
    color TEXT DEFAULT '#3B82F6',
    created_by TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS reminders (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    title TEXT NOT NULL,
    message TEXT,
    reminder_type TEXT NOT NULL,
    scheduled_at TEXT NOT NULL,
    is_sent INTEGER DEFAULT 0,
    is_read INTEGER DEFAULT 0,
    reference_id TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS projects (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL,
    name TEXT NOT NULL,
    description TEXT,
    status TEXT DEFAULT 'active',
    start_date TEXT,
    end_date TEXT,
    budget REAL,
    created_by TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS project_members (
    id TEXT PRIMARY KEY,
    project_id TEXT NOT NULL,
    employee_id TEXT NOT NULL,
    role TEXT DEFAULT 'member',
    joined_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(project_id, employee_id)
);

CREATE TABLE IF NOT EXISTS reports (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL,
    report_type TEXT NOT NULL,
    title TEXT NOT NULL,
    parameters TEXT,
    generated_by TEXT NOT NULL,
    generated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    file_url TEXT
);

CREATE TABLE IF NOT EXISTS org_units (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL,
    name TEXT NOT NULL,
    parent_id TEXT,
    unit_type TEXT DEFAULT 'department',
    manager_id TEXT,
    description TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS attendance_policies (
    id TEXT PRIMARY KEY,
    company_id TEXT NOT NULL,
    name TEXT NOT NULL,
    policy_type TEXT NOT NULL,
    rules TEXT NOT NULL,
    is_active INTEGER DEFAULT 1,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS email_queue (
    id TEXT PRIMARY KEY,
    company_id TEXT,
    to_email TEXT NOT NULL,
    to_name TEXT,
    from_email TEXT NOT NULL,
    from_name TEXT,
    subject TEXT NOT NULL,
    body TEXT NOT NULL,
    body_html TEXT,
    status TEXT NOT NULL DEFAULT 'pending',
    attempts INTEGER NOT NULL DEFAULT 0,
    max_attempts INTEGER NOT NULL DEFAULT 3,
    scheduled_at TEXT,
    sent_at TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    error_message TEXT
);
`
	_, err := db.Exec(schema)
	return err
}
