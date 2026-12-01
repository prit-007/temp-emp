-- +migrate Up

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. departments
CREATE TABLE departments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) UNIQUE NOT NULL,
    description TEXT,
    manager_id UUID,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_departments_manager_id ON departments(manager_id);

-- 2. employees
CREATE TABLE employees (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    department_id UUID,
    role VARCHAR(50) NOT NULL DEFAULT 'employee',
    joining_date DATE NOT NULL,
    manager_id UUID,
    status VARCHAR(50) DEFAULT 'active',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_employees_department_id ON employees(department_id);
CREATE INDEX idx_employees_manager_id ON employees(manager_id);
CREATE INDEX idx_employees_status ON employees(status);
CREATE INDEX idx_employees_deleted_at ON employees(deleted_at);

-- Add FK for departments.manager_id after employees table exists
ALTER TABLE departments ADD CONSTRAINT fk_departments_manager_id
    FOREIGN KEY (manager_id) REFERENCES employees(id) ON DELETE SET NULL;

ALTER TABLE employees ADD CONSTRAINT fk_employees_department_id
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL;

ALTER TABLE employees ADD CONSTRAINT fk_employees_manager_id
    FOREIGN KEY (manager_id) REFERENCES employees(id) ON DELETE SET NULL;

-- 3. attendance_events
CREATE TABLE attendance_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL,
    event_type VARCHAR(20) NOT NULL,
    event_time TIMESTAMP NOT NULL,
    location VARCHAR(255),
    device_info JSONB,
    idempotency_key VARCHAR(255) UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_attendance_events_employee_id ON attendance_events(employee_id);
CREATE INDEX idx_attendance_events_event_time ON attendance_events(event_time);
CREATE INDEX idx_attendance_events_employee_event_time ON attendance_events(employee_id, event_time);

ALTER TABLE attendance_events ADD CONSTRAINT fk_attendance_events_employee_id
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;

-- 4. attendance_summaries
CREATE TABLE attendance_summaries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL,
    date DATE NOT NULL,
    punch_in_time TIMESTAMP,
    punch_out_time TIMESTAMP,
    total_hours DECIMAL(5,2),
    break_minutes INTEGER DEFAULT 0,
    status VARCHAR(50),
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, date)
);

CREATE INDEX idx_attendance_summaries_employee_id ON attendance_summaries(employee_id);
CREATE INDEX idx_attendance_summaries_date ON attendance_summaries(date);

ALTER TABLE attendance_summaries ADD CONSTRAINT fk_attendance_summaries_employee_id
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;

-- 5. payroll_rules
CREATE TABLE payroll_rules (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    rule_type VARCHAR(100) NOT NULL,
    effective_from DATE NOT NULL,
    effective_to DATE,
    rule_definition JSONB NOT NULL,
    description TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by UUID
);

CREATE INDEX idx_payroll_rules_created_by ON payroll_rules(created_by);
CREATE INDEX idx_payroll_rules_effective_dates ON payroll_rules(effective_from, effective_to);

ALTER TABLE payroll_rules ADD CONSTRAINT fk_payroll_rules_created_by
    FOREIGN KEY (created_by) REFERENCES employees(id) ON DELETE SET NULL;

-- 6. payroll_ledger
CREATE TABLE payroll_ledger (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL,
    payroll_month DATE NOT NULL,
    entry_type VARCHAR(50) NOT NULL,
    description VARCHAR(255) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    reference_rule_id UUID,
    reference_leave_id UUID,
    reversal_of_id UUID,
    status VARCHAR(50) DEFAULT 'draft',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by UUID NOT NULL,
    approved_at TIMESTAMP,
    approved_by UUID
);

CREATE INDEX idx_payroll_ledger_employee_id ON payroll_ledger(employee_id);
CREATE INDEX idx_payroll_ledger_payroll_month ON payroll_ledger(payroll_month);
CREATE INDEX idx_payroll_ledger_reference_rule_id ON payroll_ledger(reference_rule_id);
CREATE INDEX idx_payroll_ledger_reversal_of_id ON payroll_ledger(reversal_of_id);
CREATE INDEX idx_payroll_ledger_created_by ON payroll_ledger(created_by);
CREATE INDEX idx_payroll_ledger_approved_by ON payroll_ledger(approved_by);

ALTER TABLE payroll_ledger ADD CONSTRAINT fk_payroll_ledger_employee_id
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;

ALTER TABLE payroll_ledger ADD CONSTRAINT fk_payroll_ledger_reference_rule_id
    FOREIGN KEY (reference_rule_id) REFERENCES payroll_rules(id) ON DELETE SET NULL;

ALTER TABLE payroll_ledger ADD CONSTRAINT fk_payroll_ledger_reversal_of_id
    FOREIGN KEY (reversal_of_id) REFERENCES payroll_ledger(id) ON DELETE SET NULL;

ALTER TABLE payroll_ledger ADD CONSTRAINT fk_payroll_ledger_created_by
    FOREIGN KEY (created_by) REFERENCES employees(id) ON DELETE RESTRICT;

ALTER TABLE payroll_ledger ADD CONSTRAINT fk_payroll_ledger_approved_by
    FOREIGN KEY (approved_by) REFERENCES employees(id) ON DELETE SET NULL;

-- 7. payroll_summaries
CREATE TABLE payroll_summaries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL,
    payroll_month DATE NOT NULL,
    total_earnings DECIMAL(10,2) DEFAULT 0,
    total_deductions DECIMAL(10,2) DEFAULT 0,
    net_pay DECIMAL(10,2) DEFAULT 0,
    status VARCHAR(50) DEFAULT 'draft',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, payroll_month)
);

CREATE INDEX idx_payroll_summaries_employee_id ON payroll_summaries(employee_id);
CREATE INDEX idx_payroll_summaries_payroll_month ON payroll_summaries(payroll_month);

ALTER TABLE payroll_summaries ADD CONSTRAINT fk_payroll_summaries_employee_id
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;

-- 8. leave_types
CREATE TABLE leave_types (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) UNIQUE NOT NULL,
    annual_limit DECIMAL(5,2) NOT NULL,
    description TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 9. leave_requests
CREATE TABLE leave_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL,
    leave_type_id UUID NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    days_requested DECIMAL(5,2) NOT NULL,
    reason TEXT,
    attachment_url VARCHAR(255),
    status VARCHAR(50) DEFAULT 'pending',
    approved_by UUID,
    approved_at TIMESTAMP,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_leave_requests_employee_id ON leave_requests(employee_id);
CREATE INDEX idx_leave_requests_leave_type_id ON leave_requests(leave_type_id);
CREATE INDEX idx_leave_requests_approved_by ON leave_requests(approved_by);
CREATE INDEX idx_leave_requests_status ON leave_requests(status);
CREATE INDEX idx_leave_requests_deleted_at ON leave_requests(deleted_at);
CREATE INDEX idx_leave_requests_dates ON leave_requests(start_date, end_date);

ALTER TABLE leave_requests ADD CONSTRAINT fk_leave_requests_employee_id
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;

ALTER TABLE leave_requests ADD CONSTRAINT fk_leave_requests_leave_type_id
    FOREIGN KEY (leave_type_id) REFERENCES leave_types(id) ON DELETE CASCADE;

ALTER TABLE leave_requests ADD CONSTRAINT fk_leave_requests_approved_by
    FOREIGN KEY (approved_by) REFERENCES employees(id) ON DELETE SET NULL;

-- 10. leave_balances
CREATE TABLE leave_balances (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL,
    leave_type_id UUID NOT NULL,
    year INTEGER NOT NULL,
    total_available DECIMAL(5,2) NOT NULL,
    used DECIMAL(5,2) DEFAULT 0,
    pending DECIMAL(5,2) DEFAULT 0,
    available DECIMAL(5,2) GENERATED ALWAYS AS (total_available - used - pending) STORED,
    as_of_date DATE NOT NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, leave_type_id, year)
);

CREATE INDEX idx_leave_balances_employee_id ON leave_balances(employee_id);
CREATE INDEX idx_leave_balances_leave_type_id ON leave_balances(leave_type_id);
CREATE INDEX idx_leave_balances_year ON leave_balances(year);

ALTER TABLE leave_balances ADD CONSTRAINT fk_leave_balances_employee_id
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;

ALTER TABLE leave_balances ADD CONSTRAINT fk_leave_balances_leave_type_id
    FOREIGN KEY (leave_type_id) REFERENCES leave_types(id) ON DELETE CASCADE;

-- 11. tasks
CREATE TABLE tasks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    assigned_to UUID NOT NULL,
    created_by UUID NOT NULL,
    status VARCHAR(50) DEFAULT 'todo',
    priority VARCHAR(20) DEFAULT 'medium',
    deadline DATE,
    estimated_hours DECIMAL(5,2),
    spent_hours DECIMAL(5,2) DEFAULT 0,
    category VARCHAR(100),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_tasks_assigned_to ON tasks(assigned_to);
CREATE INDEX idx_tasks_created_by ON tasks(created_by);
CREATE INDEX idx_tasks_status ON tasks(status);
CREATE INDEX idx_tasks_priority ON tasks(priority);
CREATE INDEX idx_tasks_deleted_at ON tasks(deleted_at);
CREATE INDEX idx_tasks_deadline ON tasks(deadline);

ALTER TABLE tasks ADD CONSTRAINT fk_tasks_assigned_to
    FOREIGN KEY (assigned_to) REFERENCES employees(id) ON DELETE CASCADE;

ALTER TABLE tasks ADD CONSTRAINT fk_tasks_created_by
    FOREIGN KEY (created_by) REFERENCES employees(id) ON DELETE CASCADE;

-- 12. events (audit log)
CREATE TABLE events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    entity_type VARCHAR(100) NOT NULL,
    entity_id UUID NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    actor_id UUID,
    old_values JSONB,
    new_values JSONB,
    ip_address VARCHAR(45),
    user_agent TEXT,
    timestamp TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_events_entity_type ON events(entity_type);
CREATE INDEX idx_events_entity_id ON events(entity_id);
CREATE INDEX idx_events_entity_type_entity_id ON events(entity_type, entity_id);
CREATE INDEX idx_events_event_type ON events(event_type);
CREATE INDEX idx_events_actor_id ON events(actor_id);
CREATE INDEX idx_events_timestamp ON events(timestamp);

ALTER TABLE events ADD CONSTRAINT fk_events_actor_id
    FOREIGN KEY (actor_id) REFERENCES employees(id) ON DELETE SET NULL;

-- 13. chat_messages
CREATE TABLE chat_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    room_id VARCHAR(255) NOT NULL,
    sender_id UUID NOT NULL,
    message TEXT NOT NULL,
    attachments JSONB,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    edited_at TIMESTAMP,
    deleted_at TIMESTAMP NULL
);

CREATE INDEX idx_chat_messages_room_id ON chat_messages(room_id);
CREATE INDEX idx_chat_messages_sender_id ON chat_messages(sender_id);
CREATE INDEX idx_chat_messages_room_created ON chat_messages(room_id, created_at);
CREATE INDEX idx_chat_messages_deleted_at ON chat_messages(deleted_at);

ALTER TABLE chat_messages ADD CONSTRAINT fk_chat_messages_sender_id
    FOREIGN KEY (sender_id) REFERENCES employees(id) ON DELETE CASCADE;

-- 14. salary_transfers
CREATE TABLE salary_transfers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    payroll_summary_id UUID NOT NULL,
    transfer_id VARCHAR(255) UNIQUE,
    amount DECIMAL(10,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'initiated',
    error_message TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_salary_transfers_payroll_summary_id ON salary_transfers(payroll_summary_id);
CREATE INDEX idx_salary_transfers_status ON salary_transfers(status);

ALTER TABLE salary_transfers ADD CONSTRAINT fk_salary_transfers_payroll_summary_id
    FOREIGN KEY (payroll_summary_id) REFERENCES payroll_summaries(id) ON DELETE CASCADE;

-- 15. agent_suggestions
CREATE TABLE agent_suggestions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    entity_type VARCHAR(100) NOT NULL,
    entity_id UUID,
    suggestion_type VARCHAR(100) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    confidence DECIMAL(3,2),
    proposed_action JSONB,
    status VARCHAR(50) DEFAULT 'pending',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    approved_at TIMESTAMP,
    approved_by UUID
);

CREATE INDEX idx_agent_suggestions_entity_type ON agent_suggestions(entity_type);
CREATE INDEX idx_agent_suggestions_entity_id ON agent_suggestions(entity_id);
CREATE INDEX idx_agent_suggestions_entity_type_entity_id ON agent_suggestions(entity_type, entity_id);
CREATE INDEX idx_agent_suggestions_suggestion_type ON agent_suggestions(suggestion_type);
CREATE INDEX idx_agent_suggestions_status ON agent_suggestions(status);
CREATE INDEX idx_agent_suggestions_approved_by ON agent_suggestions(approved_by);

ALTER TABLE agent_suggestions ADD CONSTRAINT fk_agent_suggestions_approved_by
    FOREIGN KEY (approved_by) REFERENCES employees(id) ON DELETE SET NULL;

-- 16. location_tracking (for real-time location pins)
CREATE TABLE location_tracking (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    accuracy DECIMAL(6, 2),
    timestamp TIMESTAMP NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_location_tracking_employee_id ON location_tracking(employee_id);
CREATE INDEX idx_location_tracking_timestamp ON location_tracking(timestamp);
CREATE INDEX idx_location_tracking_employee_timestamp ON location_tracking(employee_id, timestamp DESC);

ALTER TABLE location_tracking ADD CONSTRAINT fk_location_tracking_employee_id
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;

-- Seed data: departments (insert first, manager_id will be updated after employees are created)
INSERT INTO departments (id, name, description) VALUES
    ('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'HR', 'Human Resources Department'),
    ('b0eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'Engineering', 'Software Engineering Department'),
    ('c0eebc99-9c0b-4ef8-bb6d-6bb9bd380a33', 'Sales', 'Sales and Marketing Department'),
    ('d0eebc99-9c0b-4ef8-bb6d-6bb9bd380a44', 'Finance', 'Finance and Accounting Department');

-- Seed data: leave_types
INSERT INTO leave_types (id, name, annual_limit, description) VALUES
    ('e0eebc99-9c0b-4ef8-bb6d-6bb9bd380a55', 'Casual', 12, 'Casual leave for personal matters'),
    ('f0eebc99-9c0b-4ef8-bb6d-6bb9bd380a66', 'Sick', 8, 'Sick leave for health reasons'),
    ('a1eebc99-9c0b-4ef8-bb6d-6bb9bd380a77', 'Earned', 20, 'Earned leave accrued over time'),
    ('b1eebc99-9c0b-4ef8-bb6d-6bb9bd380a88', 'Restricted', 0, 'Restricted holidays');

-- Seed data: payroll_rules
INSERT INTO payroll_rules (id, rule_type, effective_from, effective_to, rule_definition, description) VALUES
    ('c1eebc99-9c0b-4ef8-bb6d-6bb9bd380a99', 'base_salary', '2024-01-01', NULL,
     '{"amount": 50000, "frequency": "monthly"}'::jsonb,
     'Base monthly salary'),
    ('d1eebc99-9c0b-4ef8-bb6d-6bb9bd380a00', 'DA', '2024-01-01', NULL,
     '{"percentage": 5, "base": "base_salary"}'::jsonb,
     'Dearness Allowance at 5% of base salary'),
    ('e1eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'HRA', '2024-01-01', NULL,
     '{"percentage": 15, "base": "base_salary"}'::jsonb,
     'House Rent Allowance at 15% of base salary'),
    ('f1eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'PF', '2024-01-01', NULL,
     '{"percentage": 12, "base": "base_salary", "employer_match": true}'::jsonb,
     'Provident Fund at 12% of base salary'),
    ('a2eebc99-9c0b-4ef8-bb6d-6bb9bd380a33', 'Tax', '2024-01-01', NULL,
     '{"percentage": 5, "base": "base_salary"}'::jsonb,
     'Income Tax at 5% of base salary');
