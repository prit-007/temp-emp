-- +migrate Up

CREATE TABLE IF NOT EXISTS company_settings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL UNIQUE,
    industry VARCHAR(100) NOT NULL,
    company_size VARCHAR(50) NOT NULL DEFAULT 'small',
    timezone VARCHAR(50) DEFAULT 'UTC',
    currency VARCHAR(10) DEFAULT 'USD',
    fiscal_year_start VARCHAR(10) DEFAULT '01-01',
    week_start_day VARCHAR(10) DEFAULT 'monday',
    default_language VARCHAR(10) DEFAULT 'en',
    attendance_policy JSONB DEFAULT '{}',
    payroll_config JSONB DEFAULT '{}',
    features JSONB DEFAULT '{}',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE company_settings ADD CONSTRAINT fk_company_settings_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;

CREATE TABLE IF NOT EXISTS shifts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(20) NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    grace_period_minutes INT DEFAULT 15,
    is_active BOOLEAN DEFAULT true,
    color VARCHAR(7) DEFAULT '#3B82F6',
    description TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_shifts_company_id ON shifts(company_id);
CREATE INDEX idx_shifts_code ON shifts(company_id, code);

ALTER TABLE shifts ADD CONSTRAINT fk_shifts_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;

CREATE TABLE IF NOT EXISTS employee_shifts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL,
    shift_id UUID NOT NULL,
    effective_from DATE NOT NULL,
    effective_to DATE,
    is_recurring BOOLEAN DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, shift_id, effective_from)
);

CREATE INDEX idx_employee_shifts_employee_id ON employee_shifts(employee_id);
CREATE INDEX idx_employee_shifts_shift_id ON employee_shifts(shift_id);

ALTER TABLE employee_shifts ADD CONSTRAINT fk_employee_shifts_employee_id
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;

ALTER TABLE employee_shifts ADD CONSTRAINT fk_employee_shifts_shift_id
    FOREIGN KEY (shift_id) REFERENCES shifts(id) ON DELETE CASCADE;

CREATE TABLE IF NOT EXISTS overtime_records (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    employee_id UUID NOT NULL,
    company_id UUID NOT NULL,
    date DATE NOT NULL,
    hours DECIMAL(5,2) NOT NULL,
    type VARCHAR(50) DEFAULT 'regular',
    rate_multiplier DECIMAL(3,2) DEFAULT 1.5,
    approved_by UUID,
    status VARCHAR(50) DEFAULT 'pending',
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_overtime_employee_id ON overtime_records(employee_id);
CREATE INDEX idx_overtime_company_id ON overtime_records(company_id);
CREATE INDEX idx_overtime_date ON overtime_records(date);
CREATE INDEX idx_overtime_status ON overtime_records(status);

ALTER TABLE overtime_records ADD CONSTRAINT fk_overtime_employee_id
    FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE;

ALTER TABLE overtime_records ADD CONSTRAINT fk_overtime_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;

ALTER TABLE overtime_records ADD CONSTRAINT fk_overtime_approved_by
    FOREIGN KEY (approved_by) REFERENCES employees(id) ON DELETE SET NULL;

CREATE TABLE IF NOT EXISTS branches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL,
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50),
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    phone VARCHAR(30),
    email VARCHAR(255),
    manager_id UUID,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    radius_meters DOUBLE PRECISION DEFAULT 100,
    is_headquarters BOOLEAN DEFAULT false,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_branches_company_id ON branches(company_id);
CREATE INDEX idx_branches_code ON branches(company_id, code);

ALTER TABLE branches ADD CONSTRAINT fk_branches_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;

ALTER TABLE branches ADD CONSTRAINT fk_branches_manager_id
    FOREIGN KEY (manager_id) REFERENCES employees(id) ON DELETE SET NULL;

ALTER TABLE employees ADD COLUMN branch_id UUID;
ALTER TABLE employees ADD COLUMN shift_id UUID;
ALTER TABLE employees ADD COLUMN employee_code VARCHAR(50);
ALTER TABLE employees ADD COLUMN date_of_birth DATE;
ALTER TABLE employees ADD COLUMN gender VARCHAR(20);
ALTER TABLE employees ADD COLUMN emergency_contact_name VARCHAR(255);
ALTER TABLE employees ADD COLUMN emergency_contact_phone VARCHAR(30);
ALTER TABLE employees ADD COLUMN employment_type VARCHAR(50) DEFAULT 'full_time';
ALTER TABLE employees ADD COLUMN hourly_rate DECIMAL(10,2);
ALTER TABLE employees ADD COLUMN department_id UUID;

ALTER TABLE employees ADD CONSTRAINT fk_employees_branch_id
    FOREIGN KEY (branch_id) REFERENCES branches(id) ON DELETE SET NULL;

ALTER TABLE employees ADD CONSTRAINT fk_employees_shift_id
    FOREIGN KEY (shift_id) REFERENCES shifts(id) ON DELETE SET NULL;

CREATE TABLE IF NOT EXISTS attendance_policies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL,
    name VARCHAR(100) NOT NULL,
    policy_type VARCHAR(50) NOT NULL,
    rules JSONB NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_attendance_policies_company_id ON attendance_policies(company_id);

ALTER TABLE attendance_policies ADD CONSTRAINT fk_attendance_policies_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;

CREATE TABLE IF NOT EXISTS org_units (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL,
    name VARCHAR(255) NOT NULL,
    parent_id UUID,
    unit_type VARCHAR(50) DEFAULT 'department',
    manager_id UUID,
    description TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_org_units_company_id ON org_units(company_id);
CREATE INDEX idx_org_units_parent_id ON org_units(parent_id);

ALTER TABLE org_units ADD CONSTRAINT fk_org_units_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;

ALTER TABLE org_units ADD CONSTRAINT fk_org_units_parent_id
    FOREIGN KEY (parent_id) REFERENCES org_units(id) ON DELETE CASCADE;

ALTER TABLE org_units ADD CONSTRAINT fk_org_units_manager_id
    FOREIGN KEY (manager_id) REFERENCES employees(id) ON DELETE SET NULL;

ALTER TABLE departments DROP CONSTRAINT IF EXISTS fk_departments_company_id;
ALTER TABLE departments ADD CONSTRAINT fk_departments_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;

-- +migrate Down

ALTER TABLE departments DROP CONSTRAINT IF EXISTS fk_departments_company_id;
ALTER TABLE departments ADD CONSTRAINT fk_departments_company_id
    FOREIGN KEY (company_id) REFERENCES companies(id) ON DELETE CASCADE;

DROP TABLE IF EXISTS org_units CASCADE;
DROP TABLE IF EXISTS attendance_policies CASCADE;
ALTER TABLE employees DROP CONSTRAINT IF EXISTS fk_employees_branch_id;
ALTER TABLE employees DROP CONSTRAINT IF EXISTS fk_employees_shift_id;
ALTER TABLE employees DROP COLUMN IF EXISTS branch_id;
ALTER TABLE employees DROP COLUMN IF EXISTS shift_id;
ALTER TABLE employees DROP COLUMN IF EXISTS employee_code;
ALTER TABLE employees DROP COLUMN IF EXISTS date_of_birth;
ALTER TABLE employees DROP COLUMN IF EXISTS gender;
ALTER TABLE employees DROP COLUMN IF EXISTS emergency_contact_name;
ALTER TABLE employees DROP COLUMN IF EXISTS emergency_contact_phone;
ALTER TABLE employees DROP COLUMN IF EXISTS employment_type;
ALTER TABLE employees DROP COLUMN IF EXISTS hourly_rate;
ALTER TABLE employees DROP COLUMN IF EXISTS department_id;
DROP TABLE IF EXISTS branches CASCADE;
DROP TABLE IF EXISTS overtime_records CASCADE;
DROP TABLE IF EXISTS employee_shifts CASCADE;
DROP TABLE IF EXISTS shifts CASCADE;
DROP TABLE IF EXISTS company_settings CASCADE;
