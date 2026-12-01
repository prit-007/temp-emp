-- +migrate Up
-- ──────────────────────────────────────────────
-- Mock Seed Data — Development Only
-- Run: go run app.go migrate up (after initial schema)
-- ──────────────────────────────────────────────

-- ── 1. Company ──────────────────────────────
-- Insert with placeholder owner_id, fix later
INSERT INTO companies (id, name, slug, description, owner_id, status, settings)
VALUES (
    'a0000000-0000-0000-0000-000000000001',
    'TechNova Solutions',
    'technova',
    'A mid-size software consulting firm specializing in cloud-native applications and digital transformation.',
    'b0000000-0000-0000-0000-000000000001',  -- placeholder, fixed below
    'active',
    '{"logo_url": "", "website": "https://technova.example.com"}'
);

-- ── 2. Company Settings ─────────────────────
INSERT INTO company_settings (company_id, industry, company_size, timezone, currency, fiscal_year_start, week_start_day, features)
VALUES (
    'a0000000-0000-0000-0000-000000000001',
    'Technology',
    'medium',
    'America/New_York',
    'USD',
    '01-01',
    'monday',
    '{"attendance": true, "payroll": true, "leave": true, "tasks": true, "location_tracking": true, "projects": true}'
);

-- ── 3. Branches ─────────────────────────────
INSERT INTO branches (id, company_id, name, code, address, city, state, country, latitude, longitude, radius_meters, is_headquarters, is_active)
VALUES
    ('b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'Headquarters', 'HQ', '350 Fifth Avenue', 'New York', 'NY', 'US', 40.7484, -73.9857, 200, true, true),
    ('b0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001', 'West Coast Office', 'WC', '1 Market Street', 'San Francisco', 'CA', 'US', 37.7749, -122.4194, 150, false, true),
    ('b0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000001', 'Remote Hub', 'RH', 'Virtual', 'Austin', 'TX', 'US', 30.2672, -97.7431, 500, false, true);

-- ── 4. Departments ──────────────────────────
INSERT INTO departments (id, name, description, company_id)
VALUES
    ('d0000000-0000-0000-0000-000000000001', 'Engineering', 'Software development and architecture', 'a0000000-0000-0000-0000-000000000001'),
    ('d0000000-0000-0000-0000-000000000002', 'Product', 'Product management and design', 'a0000000-0000-0000-0000-000000000001'),
    ('d0000000-0000-0000-0000-000000000003', 'Human Resources', 'People operations and recruitment', 'a0000000-0000-0000-0000-000000000001'),
    ('d0000000-0000-0000-0000-000000000004', 'Finance', 'Accounting and payroll', 'a0000000-0000-0000-0000-000000000001'),
    ('d0000000-0000-0000-0000-000000000005', 'Marketing', 'Brand and growth', 'a0000000-0000-0000-0000-000000000001');

-- ── 5. Shifts ───────────────────────────────
INSERT INTO shifts (id, company_id, name, code, start_time, end_time, grace_period_minutes, is_active, color)
VALUES
    ('s0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'Standard Day', 'STD', '09:00:00', '17:00:00', 15, true, '#3B82F6'),
    ('s0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001', 'Morning Shift', 'MNG', '07:00:00', '15:00:00', 10, true, '#10B981'),
    ('s0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000001', 'Evening Shift', 'EVG', '14:00:00', '22:00:00', 15, true, '#F59E0B');

-- ── 6. Employees ────────────────────────────
-- Passwords: Admin@123, Manager@123, Employee@123
INSERT INTO employees (id, name, email, phone, password_hash, department_id, role, joining_date, status, company_id, branch_id, shift_id, employee_code, date_of_birth, gender, employment_type, hourly_rate)
VALUES
    -- Admin
    ('e0000000-0000-0000-0000-000000000001', 'Sarah Chen', 'sarah.chen@technova.com', '+1-555-0101', '$2a$12$sPWc9lGaTqtAQPg00b2/9u8KlDUjnRF/0kwyOHCdX3iAKoFj1HK', 'd0000000-0000-0000-0000-000000000004', 'admin', '2020-01-15', 'active', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 's0000000-0000-0000-0000-000000000001', 'EMP-001', '1988-03-15', 'female', 'full_time', 75.00),
    -- Manager
    ('e0000000-0000-0000-0000-000000000002', 'Marcus Johnson', 'marcus.j@technova.com', '+1-555-0102', '$2a$12$ykMSQxY.rpDBRLcNTFdBhe1Fid82LXtqODfUIdSG4hGl5AhBrgyGC', 'd0000000-0000-0000-0000-000000000001', 'manager', '2020-06-01', 'active', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 's0000000-0000-0000-0000-000000000001', 'EMP-002', '1985-07-22', 'male', 'full_time', 65.00),
    -- Employees
    ('e0000000-0000-0000-0000-000000000003', 'Emily Rodriguez', 'emily.r@technova.com', '+1-555-0103', '$2a$12$aMUm0VGb5Cc9y6Hr6yjmm.FJ6KmjNvsWht/Ul5hXKZeDoceceC4Im', 'd0000000-0000-0000-0000-000000000001', 'employee', '2021-03-10', 'active', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 's0000000-0000-0000-0000-000000000001', 'EMP-003', '1992-11-08', 'female', 'full_time', 45.00),
    ('e0000000-0000-0000-0000-000000000004', 'James Kim', 'james.kim@technova.com', '+1-555-0104', '$2a$12$aMUm0VGb5Cc9y6Hr6yjmm.FJ6KmjNvsWht/Ul5hXKZeDoceceC4Im', 'd0000000-0000-0000-0000-000000000001', 'employee', '2021-08-20', 'active', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000002', 's0000000-0000-0000-0000-000000000001', 'EMP-004', '1990-05-14', 'male', 'full_time', 42.00),
    ('e0000000-0000-0000-0000-000000000005', 'Priya Patel', 'priya.p@technova.com', '+1-555-0105', '$2a$12$aMUm0VGb5Cc9y6Hr6yjmm.FJ6KmjNvsWht/Ul5hXKZeDoceceC4Im', 'd0000000-0000-0000-0000-000000000002', 'employee', '2022-01-05', 'active', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 's0000000-0000-0000-0000-000000000002', 'EMP-005', '1994-09-30', 'female', 'full_time', 40.00),
    ('e0000000-0000-0000-0000-000000000006', 'David Okafor', 'david.o@technova.com', '+1-555-0106', '$2a$12$aMUm0VGb5Cc9y6Hr6yjmm.FJ6KmjNvsWht/Ul5hXKZeDoceceC4Im', 'd0000000-0000-0000-0000-000000000001', 'employee', '2022-04-18', 'active', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000003', 's0000000-0000-0000-0000-000000000001', 'EMP-006', '1991-02-17', 'male', 'full_time', 38.00),
    ('e0000000-0000-0000-0000-000000000007', 'Lisa Wang', 'lisa.w@technova.com', '+1-555-0107', '$2a$12$aMUm0VGb5Cc9y6Hr6yjmm.FJ6KmjNvsWht/Ul5hXKZeDoceceC4Im', 'd0000000-0000-0000-0000-000000000003', 'employee', '2022-09-01', 'active', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 's0000000-0000-0000-0000-000000000001', 'EMP-007', '1989-12-25', 'female', 'full_time', 44.00),
    ('e0000000-0000-0000-0000-000000000008', 'Alex Thompson', 'alex.t@technova.com', '+1-555-0108', '$2a$12$aMUm0VGb5Cc9y6Hr6yjmm.FJ6KmjNvsWht/Ul5hXKZeDoceceC4Im', 'd0000000-0000-0000-0000-000000000005', 'employee', '2023-02-14', 'active', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000002', 's0000000-0000-0000-0000-000000000003', 'EMP-008', '1995-06-11', 'male', 'full_time', 35.00),
    ('e0000000-0000-0000-0000-000000000009', 'Nina Petrova', 'nina.p@technova.com', '+1-555-0109', '$2a$12$aMUm0VGb5Cc9y6Hr6yjmm.FJ6KmjNvsWht/Ul5hXKZeDoceceC4Im', 'd0000000-0000-0000-0000-000000000001', 'employee', '2023-06-01', 'active', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 's0000000-0000-0000-0000-000000000001', 'EMP-009', '1993-04-03', 'female', 'part_time', 30.00),
    ('e0000000-0000-0000-0000-000000000010', 'Robert Garcia', 'robert.g@technova.com', '+1-555-0110', '$2a$12$aMUm0VGb5Cc9y6Hr6yjmm.FJ6KmjNvsWht/Ul5hXKZeDoceceC4Im', 'd0000000-0000-0000-0000-000000000004', 'employee', '2023-10-15', 'active', 'a0000000-0000-0000-0000-000000000001', 'b0000000-0000-0000-0000-000000000001', 's0000000-0000-0000-0000-000000000001', 'EMP-010', '1987-08-19', 'male', 'full_time', 48.00);

-- ── 7. Fix circular references ──────────────
UPDATE companies SET owner_id = 'e0000000-0000-0000-0000-000000000001' WHERE id = 'a0000000-0000-0000-0000-000000000001';
UPDATE departments SET manager_id = 'e0000000-0000-0000-0000-000000000002' WHERE id = 'd0000000-0000-0000-0000-000000000001';
UPDATE departments SET manager_id = 'e0000000-0000-0000-0000-000000000005' WHERE id = 'd0000000-0000-0000-0000-000000000002';
UPDATE departments SET manager_id = 'e0000000-0000-0000-0000-000000000007' WHERE id = 'd0000000-0000-0000-0000-000000000003';
UPDATE departments SET manager_id = 'e0000000-0000-0000-0000-000000000010' WHERE id = 'd0000000-0000-0000-0000-000000000004';
UPDATE departments SET manager_id = 'e0000000-0000-0000-0000-000000000008' WHERE id = 'd0000000-0000-0000-0000-000000000005';

-- ── 8. Company Members ──────────────────────
INSERT INTO company_members (company_id, employee_id, role, status)
SELECT 'a0000000-0000-0000-0000-000000000001', id, role, status FROM employees;

-- ── 9. Employee Shifts ──────────────────────
INSERT INTO employee_shifts (employee_id, shift_id, effective_from, is_recurring)
SELECT id, shift_id, '2024-01-01', true FROM employees WHERE shift_id IS NOT NULL;

-- ── 10. Company Locations (geofences) ───────
INSERT INTO company_locations (id, company_id, name, latitude, longitude, radius_meters, is_primary)
VALUES
    ('cl000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'NYC Headquarters', 40.7484, -73.9857, 200, true),
    ('cl000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001', 'SF Office', 37.7749, -122.4194, 150, false),
    ('cl000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000001', 'Austin Hub', 30.2672, -97.7431, 500, false);

-- ── 11. Leave Types ─────────────────────────
INSERT INTO leave_types (id, name, annual_limit, description, company_id)
VALUES
    ('lt000000-0000-0000-0000-000000000001', 'Annual Leave', 20, 'Paid time off for vacation and personal use', 'a0000000-0000-0000-0000-000000000001'),
    ('lt000000-0000-0000-0000-000000000002', 'Sick Leave', 10, 'Medical and health-related absences', 'a0000000-0000-0000-0000-000000000001'),
    ('lt000000-0000-0000-0000-000000000003', 'Personal Leave', 5, 'Personal matters and emergencies', 'a0000000-0000-0000-0000-000000000001'),
    ('lt000000-0000-0000-0000-000000000004', 'Maternity Leave', 90, 'Maternity and parental leave', 'a0000000-0000-0000-0000-000000000001'),
    ('lt000000-0000-0000-0000-000000000005', 'Bereavement Leave', 5, 'Compassionate leave for family loss', 'a0000000-0000-0000-0000-000000000001');

-- ── 12. Leave Balances (2025) ───────────────
INSERT INTO leave_balances (employee_id, leave_type_id, year, total_available, used, pending, as_of_date)
SELECT e.id, lt.id, 2025, lt.annual_limit,
    CASE WHEN lt.name = 'Annual Leave' THEN FLOOR(RANDOM() * 8)
         WHEN lt.name = 'Sick Leave' THEN FLOOR(RANDOM() * 3)
         ELSE 0 END,
    CASE WHEN lt.name = 'Annual Leave' THEN FLOOR(RANDOM() * 2) ELSE 0 END,
    CURRENT_DATE
FROM employees e
CROSS JOIN leave_types lt
WHERE e.company_id = 'a0000000-0000-0000-0000-000000000001';

-- ── 13. Leave Requests ──────────────────────
INSERT INTO leave_requests (employee_id, leave_type_id, start_date, end_date, days_requested, reason, status, approved_by, company_id)
VALUES
    ('e0000000-0000-0000-0000-000000000003', 'lt000000-0000-0000-0000-000000000001', '2025-04-07', '2025-04-11', 5, 'Family vacation to Colorado', 'approved', 'e0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000004', 'lt000000-0000-0000-0000-000000000002', '2025-04-03', '2025-04-04', 2, 'Flu and fever', 'approved', 'e0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000005', 'lt000000-0000-0000-0000-000000000001', '2025-04-14', '2025-04-18', 5, 'Travel to India for wedding', 'pending', NULL, 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000006', 'lt000000-0000-0000-0000-000000000003', '2025-04-10', '2025-04-10', 1, 'Bank appointment and errands', 'pending', NULL, 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000009', 'lt000000-0000-0000-0000-000000000002', '2025-03-28', '2025-03-28', 1, 'Dental surgery', 'approved', 'e0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000008', 'lt000000-0000-0000-0000-000000000001', '2025-04-21', '2025-04-25', 5, 'Spring break trip', 'rejected', 'e0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000007', 'lt000000-0000-0000-0000-000000000005', '2025-04-02', '2025-04-03', 2, 'Family bereavement', 'approved', 'e0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001');

-- ── 14. Attendance Summaries (last 10 days) ─
INSERT INTO attendance_summaries (employee_id, date, punch_in_time, punch_out_time, total_hours, break_minutes, status, company_id)
SELECT
    e.id,
    d::date,
    d + INTERVAL '8 hours' + (RANDOM() * INTERVAL '1 hour'),
    d + INTERVAL '17 hours' + (RANDOM() * INTERVAL '2 hours'),
    ROUND((8 + RANDOM() * 2)::numeric, 1),
    (30 + FLOOR(RANDOM() * 30))::int,
    CASE WHEN RANDOM() > 0.1 THEN 'present' WHEN RANDOM() > 0.05 THEN 'late' ELSE 'absent' END,
    e.company_id
FROM employees e
CROSS JOIN generate_series(CURRENT_DATE - INTERVAL '10 days', CURRENT_DATE - INTERVAL '1 day', INTERVAL '1 day') d
WHERE e.status = 'active'
  AND EXTRACT(DOW FROM d) BETWEEN 1 AND 5;

-- ── 15. Attendance Events (recent) ──────────
INSERT INTO attendance_events (employee_id, event_type, event_time, location, company_id, idempotency_key)
SELECT
    e.id,
    'punch_in',
    CURRENT_DATE + INTERVAL '8 hours' + (RANDOM() * INTERVAL '1 hour'),
    'Office - Main Entrance',
    e.company_id,
    'evt-in-' || e.id || '-' || CURRENT_DATE
FROM employees e
WHERE e.status = 'active';

-- ── 16. Projects ────────────────────────────
INSERT INTO projects (id, company_id, name, description, status, start_date, end_date, budget, created_by)
VALUES
    ('p0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'Cloud Migration', 'Migrate legacy systems to AWS cloud infrastructure', 'active', '2025-01-15', '2025-08-30', 250000.00, 'e0000000-0000-0000-0000-000000000002'),
    ('p0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001', 'Mobile App v2', 'Redesign and rebuild the customer-facing mobile application', 'active', '2025-02-01', '2025-06-30', 180000.00, 'e0000000-0000-0000-0000-000000000005'),
    ('p0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000001', 'API Gateway', 'Build unified API gateway for all microservices', 'active', '2025-03-01', '2025-07-15', 120000.00, 'e0000000-0000-0000-0000-000000000002'),
    ('p0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000001', 'Data Analytics Dashboard', 'Real-time analytics and reporting platform', 'planning', '2025-05-01', '2025-10-31', 200000.00, 'e0000000-0000-0000-0000-000000000001');

-- ── 17. Project Members ─────────────────────
INSERT INTO project_members (project_id, employee_id, role)
VALUES
    ('p0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000002', 'lead'),
    ('p0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000003', 'member'),
    ('p0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000004', 'member'),
    ('p0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000006', 'member'),
    ('p0000000-0000-0000-0000-000000000002', 'e0000000-0000-0000-0000-000000000005', 'lead'),
    ('p0000000-0000-0000-0000-000000000002', 'e0000000-0000-0000-0000-000000000009', 'member'),
    ('p0000000-0000-0000-0000-000000000003', 'e0000000-0000-0000-0000-000000000002', 'lead'),
    ('p0000000-0000-0000-0000-000000000003', 'e0000000-0000-0000-0000-000000000003', 'member'),
    ('p0000000-0000-0000-0000-000000000004', 'e0000000-0000-0000-0000-000000000001', 'lead'),
    ('p0000000-0000-0000-0000-000000000004', 'e0000000-0000-0000-0000-000000000010', 'member');

-- ── 18. Tasks ───────────────────────────────
INSERT INTO tasks (title, description, assigned_to, created_by, status, priority, deadline, estimated_hours, spent_hours, category, company_id, project_id)
VALUES
    -- Cloud Migration tasks
    ('Set up AWS VPC and subnets', 'Configure VPC, public/private subnets, NAT gateways, and route tables', 'e0000000-0000-0000-0000-000000000003', 'e0000000-0000-0000-0000-000000000002', 'done', 'high', '2025-03-15', 8, 7, 'Infrastructure', 'a0000000-0000-0000-0000-000000000001', 'p0000000-0000-0000-0000-000000000001'),
    ('Migrate database to RDS', 'Export production data and import to RDS PostgreSQL instance', 'e0000000-0000-0000-0000-000000000004', 'e0000000-0000-0000-0000-000000000002', 'in_progress', 'high', '2025-04-10', 16, 10, 'Database', 'a0000000-0000-0000-0000-000000000001', 'p0000000-0000-0000-0000-000000000001'),
    ('Configure CI/CD pipeline', 'Set up GitHub Actions for automated testing and deployment', 'e0000000-0000-0000-0000-000000000006', 'e0000000-0000-0000-0000-000000000002', 'in_progress', 'medium', '2025-04-20', 12, 6, 'DevOps', 'a0000000-0000-0000-0000-000000000001', 'p0000000-0000-0000-0000-000000000001'),
    ('Load testing for new infra', 'Run load tests against staging environment with 10k concurrent users', 'e0000000-0000-0000-0000-000000000003', 'e0000000-0000-0000-0000-000000000002', 'todo', 'medium', '2025-05-01', 8, 0, 'Testing', 'a0000000-0000-0000-0000-000000000001', 'p0000000-0000-0000-0000-000000000001'),

    -- Mobile App v2 tasks
    ('Design new onboarding flow', 'Create wireframes and prototypes for the new user onboarding experience', 'e0000000-0000-0000-0000-000000000005', 'e0000000-0000-0000-0000-000000000005', 'done', 'high', '2025-03-01', 10, 10, 'Design', 'a0000000-0000-0000-0000-000000000001', 'p0000000-0000-0000-0000-000000000002'),
    ('Implement push notifications', 'Integrate Firebase Cloud Messaging for push notification delivery', 'e0000000-0000-0000-0000-000000000009', 'e0000000-0000-0000-0000-000000000005', 'in_progress', 'high', '2025-04-15', 14, 8, 'Feature', 'a0000000-0000-0000-0000-000000000001', 'p0000000-0000-0000-0000-000000000002'),
    ('Offline mode support', 'Implement local caching and sync for offline usage', 'e0000000-0000-0000-0000-000000000009', 'e0000000-0000-0000-0000-000000000005', 'todo', 'medium', '2025-05-15', 20, 0, 'Feature', 'a0000000-0000-0000-0000-000000000001', 'p0000000-0000-0000-0000-000000000002'),
    ('App store submission', 'Prepare screenshots, descriptions, and submit to App Store and Play Store', 'e0000000-0000-0000-0000-000000000005', 'e0000000-0000-0000-0000-000000000005', 'todo', 'low', '2025-06-15', 4, 0, 'Release', 'a0000000-0000-0000-0000-000000000001', 'p0000000-0000-0000-0000-000000000002'),

    -- General tasks (no project)
    ('Update employee handbook', 'Revise policies for remote work and flexible hours', 'e0000000-0000-0000-0000-000000000007', 'e0000000-0000-0000-0000-000000000001', 'in_progress', 'medium', '2025-04-30', 6, 3, 'HR', 'a0000000-0000-0000-0000-000000000001', NULL),
    ('Q1 financial report', 'Compile quarterly revenue, expenses, and payroll summary', 'e0000000-0000-0000-0000-000000000010', 'e0000000-0000-0000-0000-000000000001', 'todo', 'high', '2025-04-15', 12, 0, 'Finance', 'a0000000-0000-0000-0000-000000000001', NULL),
    ('Office supply inventory', 'Audit and reorder office supplies for Q2', 'e0000000-0000-0000-0000-000000000007', 'e0000000-0000-0000-0000-000000000007', 'done', 'low', '2025-04-01', 2, 2, 'Admin', 'a0000000-0000-0000-0000-000000000001', NULL),
    ('Brand refresh campaign', 'Update website copy, social media assets, and email templates', 'e0000000-0000-0000-0000-000000000008', 'e0000000-0000-0000-0000-000000000008', 'in_progress', 'medium', '2025-04-25', 16, 9, 'Marketing', 'a0000000-0000-0000-0000-000000000001', NULL);

-- ── 19. Payroll Summaries (March 2025) ──────
INSERT INTO payroll_summaries (employee_id, payroll_month, total_earnings, total_deductions, net_pay, status, company_id)
VALUES
    ('e0000000-0000-0000-0000-000000000001', '2025-03-01', 13000.00, 2600.00, 10400.00, 'paid', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000002', '2025-03-01', 11200.00, 2240.00, 8960.00, 'paid', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000003', '2025-03-01', 7800.00, 1560.00, 6240.00, 'paid', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000004', '2025-03-01', 7280.00, 1456.00, 5824.00, 'paid', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000005', '2025-03-01', 6933.00, 1387.00, 5546.00, 'paid', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000006', '2025-03-01', 6587.00, 1317.00, 5270.00, 'paid', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000007', '2025-03-01', 7627.00, 1525.00, 6102.00, 'paid', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000008', '2025-03-01', 6067.00, 1213.00, 4854.00, 'paid', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000009', '2025-03-01', 5200.00, 1040.00, 4160.00, 'paid', 'a0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000010', '2025-03-01', 8320.00, 1664.00, 6656.00, 'paid', 'a0000000-0000-0000-0000-000000000001');

-- ── 20. Payroll Ledger (sample entries) ─────
INSERT INTO payroll_ledger (employee_id, payroll_month, entry_type, description, amount, status, company_id, created_by)
VALUES
    ('e0000000-0000-0000-0000-000000000001', '2025-03-01', 'earning', 'Base Salary', 12000.00, 'approved', 'a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000001', '2025-03-01', 'earning', 'Performance Bonus', 1000.00, 'approved', 'a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000001', '2025-03-01', 'deduction', 'Federal Tax', -1800.00, 'approved', 'a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000001', '2025-03-01', 'deduction', 'Health Insurance', -400.00, 'approved', 'a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000001', '2025-03-01', 'deduction', '401k Contribution', -400.00, 'approved', 'a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000003', '2025-03-01', 'earning', 'Base Salary', 7200.00, 'approved', 'a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000003', '2025-03-01', 'earning', 'Overtime (6 hrs)', 600.00, 'approved', 'a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000003', '2025-03-01', 'deduction', 'Federal Tax', -1080.00, 'approved', 'a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000003', '2025-03-01', 'deduction', 'State Tax', -300.00, 'approved', 'a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001'),
    ('e0000000-0000-0000-0000-000000000003', '2025-03-01', 'deduction', 'Health Insurance', -180.00, 'approved', 'a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001');

-- ── 21. Calendar Events ─────────────────────
INSERT INTO calendar_events (company_id, title, description, event_type, start_date, end_date, is_all_day, color, created_by)
VALUES
    ('a0000000-0000-0000-0000-000000000001', 'Company All-Hands', 'Quarterly review and roadmap presentation', 'meeting', '2025-04-07', '2025-04-07', true, '#3B82F6', 'e0000000-0000-0000-0000-000000000001'),
    ('a0000000-0000-0000-0000-000000000001', 'Team Building Event', 'Outdoor activities and dinner at Central Park', 'social', '2025-04-12', '2025-04-12', true, '#10B981', 'e0000000-0000-0000-0000-000000000007'),
    ('a0000000-0000-0000-0000-000000000001', 'Sprint Review', 'Demo of Cloud Migration progress', 'meeting', '2025-04-11', '2025-04-11', false, '#F59E0B', 'e0000000-0000-0000-0000-000000000002'),
    ('a0000000-0000-0000-0000-000000000001', 'Good Friday', 'Company holiday', 'holiday', '2025-04-18', '2025-04-18', true, '#EF4444', 'e0000000-0000-0000-0000-000000000001'),
    ('a0000000-0000-0000-0000-000000000001', 'Product Launch', 'Mobile App v2 public release', 'milestone', '2025-06-30', '2025-06-30', true, '#8B5CF6', 'e0000000-0000-0000-0000-000000000005'),
    ('a0000000-0000-0000-0000-000000000001', 'Tax Day Deadline', 'Q1 tax filing deadline', 'reminder', '2025-04-15', '2025-04-15', true, '#F97316', 'e0000000-0000-0000-0000-000000000010');

-- ── 22. Location Tracking (recent pins) ─────
INSERT INTO location_tracking (employee_id, latitude, longitude, accuracy, timestamp, company_id)
SELECT
    e.id,
    40.7484 + (RANDOM() - 0.5) * 0.01,
    -73.9857 + (RANDOM() - 0.5) * 0.01,
    5 + RANDOM() * 20,
    CURRENT_TIMESTAMP - (RANDOM() * INTERVAL '2 hours'),
    e.company_id
FROM employees e
WHERE e.status = 'active' AND e.branch_id = 'b0000000-0000-0000-0000-000000000001';

-- ── 23. Location History ────────────────────
INSERT INTO location_history (employee_id, company_id, latitude, longitude, accuracy, altitude, speed, timestamp, event_type)
SELECT
    e.id,
    e.company_id,
    40.7484 + (RANDOM() - 0.5) * 0.02,
    -73.9857 + (RANDOM() - 0.5) * 0.02,
    5 + RANDOM() * 15,
    10 + RANDOM() * 5,
    RANDOM() * 5,
    CURRENT_TIMESTAMP - (RANDOM() * INTERVAL '24 hours'),
    CASE WHEN RANDOM() > 0.5 THEN 'ping' ELSE 'movement' END
FROM employees e
WHERE e.status = 'active'
LIMIT 30;

-- ── 24. Overtime Records ────────────────────
INSERT INTO overtime_records (employee_id, company_id, date, hours, type, rate_multiplier, approved_by, status, notes)
VALUES
    ('e0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000001', '2025-03-25', 3.5, 'regular', 1.5, 'e0000000-0000-0000-0000-000000000002', 'approved', 'Cloud migration deadline push'),
    ('e0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000001', '2025-03-27', 2.0, 'regular', 1.5, 'e0000000-0000-0000-0000-000000000002', 'approved', 'Database migration testing'),
    ('e0000000-0000-0000-0000-000000000006', 'a0000000-0000-0000-0000-000000000001', '2025-03-28', 4.0, 'weekend', 2.0, 'e0000000-0000-0000-0000-000000000002', 'approved', 'Weekend CI/CD setup'),
    ('e0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000001', '2025-04-01', 2.5, 'regular', 1.5, NULL, 'pending', 'RDS performance tuning'),
    ('e0000000-0000-0000-0000-000000000009', 'a0000000-0000-0000-0000-000000000001', '2025-04-02', 1.5, 'regular', 1.5, NULL, 'pending', 'Push notification debugging');

-- ── 25. Reminders ───────────────────────────
INSERT INTO reminders (company_id, user_id, title, message, reminder_type, scheduled_at, is_sent, is_read)
VALUES
    ('a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000003', 'Timesheet Due', 'Please submit your timesheet for this week', 'timesheet', CURRENT_TIMESTAMP - INTERVAL '1 day', true, true),
    ('a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000005', 'Leave Balance', 'You have 15 days of annual leave remaining', 'leave_balance', CURRENT_TIMESTAMP - INTERVAL '2 days', true, false),
    ('a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000002', 'Approval Pending', '3 leave requests awaiting your approval', 'approval', CURRENT_TIMESTAMP, true, false),
    ('a0000000-0000-0000-0000-000000000001', 'e0000000-0000-0000-0000-000000000001', 'Payroll Review', 'March payroll summary is ready for review', 'payroll', CURRENT_TIMESTAMP + INTERVAL '1 hour', false, false);

-- ── 26. Attendance Policies ─────────────────
INSERT INTO attendance_policies (company_id, name, policy_type, rules, is_active)
VALUES
    ('a0000000-0000-0000-0000-000000000001', 'Standard Attendance', 'punch_in_out', '{"required_punch_in": true, "required_punch_out": true, "grace_period_minutes": 15, "auto_punch_out_hours": 12}', true),
    ('a0000000-0000-0000-0000-000000000001', 'Remote Work Policy', 'location_based', '{"geofence_required": false, "min_hours_per_day": 7, "max_remote_days_per_week": 3}', true);

-- ── 27. Audit Events ────────────────────────
INSERT INTO events (entity_type, entity_id, event_type, actor_id, company_id, timestamp)
VALUES
    ('employee', 'e0000000-0000-0000-0000-000000000003', 'created', 'e0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', '2021-03-10 09:00:00'),
    ('leave_request', 'lr000000-0000-0000-0000-000000000001', 'approved', 'e0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001', '2025-04-01 14:30:00'),
    ('task', 't0000000-0000-0000-0000-000000000001', 'completed', 'e0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000001', '2025-03-14 16:45:00'),
    ('payroll', 'ps000000-0000-0000-0000-000000000001', 'processed', 'e0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', '2025-03-31 10:00:00');

-- ── Done ────────────────────────────────────
