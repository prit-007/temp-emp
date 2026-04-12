-- Migration: Email Notifications Queue
-- Created: 2026-04-12

CREATE TABLE IF NOT EXISTS email_queue (
    id TEXT PRIMARY KEY,
    company_id TEXT REFERENCES companies(id),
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
    created_at TEXT NOT NULL DEFAULT NOW(),
    updated_at TEXT NOT NULL DEFAULT NOW(),
    error_message TEXT
);

CREATE INDEX idx_email_queue_status ON email_queue(status);
CREATE INDEX idx_email_queue_scheduled_at ON email_queue(scheduled_at);
CREATE INDEX idx_email_queue_company ON email_queue(company_id);

-- Email Templates Table
CREATE TABLE IF NOT EXISTS email_templates (
    id TEXT PRIMARY KEY,
    company_id TEXT REFERENCES companies(id),
    name TEXT NOT NULL,
    subject TEXT NOT NULL,
    body TEXT NOT NULL,
    body_html TEXT,
    event_type TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TEXT NOT NULL DEFAULT NOW(),
    updated_at TEXT NOT NULL DEFAULT NOW(),
    UNIQUE(company_id, event_type)
);

-- Email Preferences per Employee
CREATE TABLE IF NOT EXISTS email_preferences (
    id TEXT PRIMARY KEY,
    employee_id TEXT NOT NULL REFERENCES employees(id),
    leave_requested BOOLEAN NOT NULL DEFAULT true,
    leave_approved BOOLEAN NOT NULL DEFAULT true,
    leave_rejected BOOLEAN NOT NULL DEFAULT true,
    overtime_requested BOOLEAN NOT NULL DEFAULT true,
    payroll_processed BOOLEAN NOT NULL DEFAULT true,
    password_reset BOOLEAN NOT NULL DEFAULT true,
    company_invitation BOOLEAN NOT NULL DEFAULT true,
    daily_attendance_summary BOOLEAN NOT NULL DEFAULT false,
    weekly_report BOOLEAN NOT NULL DEFAULT false,
    created_at TEXT NOT NULL DEFAULT NOW(),
    updated_at TEXT NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_email_preferences_employee ON email_preferences(employee_id);
