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
