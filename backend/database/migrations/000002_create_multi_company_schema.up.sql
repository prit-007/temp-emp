-- +migrate Up

CREATE TABLE companies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    owner_id UUID NOT NULL,
    status VARCHAR(50) DEFAULT 'active',
    settings JSONB DEFAULT '{}',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_companies_owner_id ON companies(owner_id);
CREATE INDEX idx_companies_slug ON companies(slug);
CREATE INDEX idx_companies_status ON companies(status);
CREATE INDEX idx_companies_deleted_at ON companies(deleted_at);

CREATE TABLE company_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL,
    employee_id UUID NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'employee',
    status VARCHAR(50) DEFAULT 'active',
    joined_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    left_at TIMESTAMP NULL,
    UNIQUE(company_id, employee_id)
);

CREATE INDEX idx_company_members_company_id ON company_members(company_id);
CREATE INDEX idx_company_members_employee_id ON company_members(employee_id);
CREATE INDEX idx_company_members_status ON company_members(status);

ALTER TABLE companies ADD CONSTRAINT fk_companies_owner_id
    FOREIGN KEY (owner_id) REFERENCES employees(id) ON DELETE RESTRICT;

ALTER TABLE company_members ADD CONSTRAINT fk_company_members_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;

ALTER TABLE company_members ADD CONSTRAINT fk_company_members_employee_id
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;

ALTER TABLE departments ADD COLUMN company_id UUID;
ALTER TABLE departments ADD CONSTRAINT fk_departments_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;
CREATE INDEX idx_departments_company_id ON departments(company_id);

ALTER TABLE employees ADD COLUMN company_id UUID;
ALTER TABLE employees ADD CONSTRAINT fk_employees_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_employees_company_id ON employees(company_id);

ALTER TABLE attendance_events ADD COLUMN company_id UUID;
ALTER TABLE attendance_events ADD CONSTRAINT fk_attendance_events_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_attendance_events_company_id ON attendance_events(company_id);

ALTER TABLE attendance_summaries ADD COLUMN company_id UUID;
ALTER TABLE attendance_summaries ADD CONSTRAINT fk_attendance_summaries_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_attendance_summaries_company_id ON attendance_summaries(company_id);

ALTER TABLE payroll_rules ADD COLUMN company_id UUID;
ALTER TABLE payroll_rules ADD CONSTRAINT fk_payroll_rules_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_payroll_rules_company_id ON payroll_rules(company_id);

ALTER TABLE payroll_ledger ADD COLUMN company_id UUID;
ALTER TABLE payroll_ledger ADD CONSTRAINT fk_payroll_ledger_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_payroll_ledger_company_id ON payroll_ledger(company_id);

ALTER TABLE payroll_summaries ADD COLUMN company_id UUID;
ALTER TABLE payroll_summaries ADD CONSTRAINT fk_payroll_summaries_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_payroll_summaries_company_id ON payroll_summaries(company_id);

ALTER TABLE leave_types ADD COLUMN company_id UUID;
ALTER TABLE leave_types ADD CONSTRAINT fk_leave_types_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_leave_types_company_id ON leave_types(company_id);

ALTER TABLE leave_requests ADD COLUMN company_id UUID;
ALTER TABLE leave_requests ADD CONSTRAINT fk_leave_requests_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_leave_requests_company_id ON leave_requests(company_id);

ALTER TABLE leave_balances ADD COLUMN company_id UUID;
ALTER TABLE leave_balances ADD CONSTRAINT fk_leave_balances_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_leave_balances_company_id ON leave_balances(company_id);

ALTER TABLE tasks ADD COLUMN company_id UUID;
ALTER TABLE tasks ADD CONSTRAINT fk_tasks_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_tasks_company_id ON tasks(company_id);

ALTER TABLE events ADD COLUMN company_id UUID;
ALTER TABLE events ADD CONSTRAINT fk_events_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_events_company_id ON events(company_id);

ALTER TABLE chat_messages ADD COLUMN company_id UUID;
ALTER TABLE chat_messages ADD CONSTRAINT fk_chat_messages_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_chat_messages_company_id ON chat_messages(company_id);

ALTER TABLE salary_transfers ADD COLUMN company_id UUID;
ALTER TABLE salary_transfers ADD CONSTRAINT fk_salary_transfers_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_salary_transfers_company_id ON salary_transfers(company_id);

ALTER TABLE agent_suggestions ADD COLUMN company_id UUID;
ALTER TABLE agent_suggestions ADD CONSTRAINT fk_agent_suggestions_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_agent_suggestions_company_id ON agent_suggestions(company_id);

ALTER TABLE location_tracking ADD COLUMN company_id UUID;
ALTER TABLE location_tracking ADD CONSTRAINT fk_location_tracking_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE SET NULL;
CREATE INDEX idx_location_tracking_company_id ON location_tracking(company_id);
