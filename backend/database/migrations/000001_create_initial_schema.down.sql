-- +migrate Down

-- Drop tables in reverse dependency order
DROP TABLE IF EXISTS location_tracking;
DROP TABLE IF EXISTS agent_suggestions;
DROP TABLE IF EXISTS salary_transfers;
DROP TABLE IF EXISTS chat_messages;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS tasks;
DROP TABLE IF EXISTS leave_balances;
DROP TABLE IF EXISTS leave_requests;
DROP TABLE IF EXISTS leave_types;
DROP TABLE IF EXISTS payroll_summaries;
DROP TABLE IF EXISTS payroll_ledger;
DROP TABLE IF EXISTS payroll_rules;
DROP TABLE IF EXISTS attendance_summaries;
DROP TABLE IF EXISTS attendance_events;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;
