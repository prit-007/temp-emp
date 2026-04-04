-- +migrate Down

ALTER TABLE location_tracking DROP CONSTRAINT IF EXISTS fk_location_tracking_company_id;
ALTER TABLE location_tracking DROP COLUMN IF EXISTS company_id;

ALTER TABLE agent_suggestions DROP CONSTRAINT IF EXISTS fk_agent_suggestions_company_id;
ALTER TABLE agent_suggestions DROP COLUMN IF EXISTS company_id;

ALTER TABLE salary_transfers DROP CONSTRAINT IF EXISTS fk_salary_transfers_company_id;
ALTER TABLE salary_transfers DROP COLUMN IF EXISTS company_id;

ALTER TABLE chat_messages DROP CONSTRAINT IF EXISTS fk_chat_messages_company_id;
ALTER TABLE chat_messages DROP COLUMN IF EXISTS company_id;

ALTER TABLE events DROP CONSTRAINT IF EXISTS fk_events_company_id;
ALTER TABLE events DROP COLUMN IF EXISTS company_id;

ALTER TABLE tasks DROP CONSTRAINT IF EXISTS fk_tasks_company_id;
ALTER TABLE tasks DROP COLUMN IF EXISTS company_id;

ALTER TABLE leave_balances DROP CONSTRAINT IF EXISTS fk_leave_balances_company_id;
ALTER TABLE leave_balances DROP COLUMN IF EXISTS company_id;

ALTER TABLE leave_requests DROP CONSTRAINT IF EXISTS fk_leave_requests_company_id;
ALTER TABLE leave_requests DROP COLUMN IF EXISTS company_id;

ALTER TABLE leave_types DROP CONSTRAINT IF EXISTS fk_leave_types_company_id;
ALTER TABLE leave_types DROP COLUMN IF EXISTS company_id;

ALTER TABLE payroll_summaries DROP CONSTRAINT IF EXISTS fk_payroll_summaries_company_id;
ALTER TABLE payroll_summaries DROP COLUMN IF EXISTS company_id;

ALTER TABLE payroll_ledger DROP CONSTRAINT IF EXISTS fk_payroll_ledger_company_id;
ALTER TABLE payroll_ledger DROP COLUMN IF EXISTS company_id;

ALTER TABLE payroll_rules DROP CONSTRAINT IF EXISTS fk_payroll_rules_company_id;
ALTER TABLE payroll_rules DROP COLUMN IF EXISTS company_id;

ALTER TABLE attendance_summaries DROP CONSTRAINT IF EXISTS fk_attendance_summaries_company_id;
ALTER TABLE attendance_summaries DROP COLUMN IF EXISTS company_id;

ALTER TABLE attendance_events DROP CONSTRAINT IF EXISTS fk_attendance_events_company_id;
ALTER TABLE attendance_events DROP COLUMN IF EXISTS company_id;

ALTER TABLE employees DROP CONSTRAINT IF EXISTS fk_employees_company_id;
ALTER TABLE employees DROP COLUMN IF EXISTS company_id;

ALTER TABLE departments DROP CONSTRAINT IF EXISTS fk_departments_company_id;
ALTER TABLE departments DROP COLUMN IF EXISTS company_id;

DROP TABLE IF EXISTS company_members;
DROP TABLE IF EXISTS companies;
