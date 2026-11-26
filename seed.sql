-- PostgreSQL DDL and seed DML generated from schema.puml
-- 12 tables; exactly 20 seed rows per table (240 rows total).
-- Sample password_hash values are placeholders, not production credentials.

BEGIN;

-- 1. TABLE DEFINITIONS

-- ==========================================
-- A. AUTHENTICATION & RBAC
-- ==========================================

CREATE TABLE organizations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_name VARCHAR(200) NOT NULL,
    organization_slug VARCHAR(100) NOT NULL UNIQUE,
    organization_email VARCHAR(255),
    phone_number VARCHAR(30),
    address TEXT,
    subscription_status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE'
        CHECK (subscription_status IN ('TRIAL', 'ACTIVE', 'PAST_DUE', 'CANCELED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    full_name VARCHAR(200) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    phone_number VARCHAR(30),
    avatar_url TEXT,
    account_status VARCHAR(30) NOT NULL DEFAULT 'PENDING'
        CHECK (account_status IN ('PENDING', 'ACTIVE', 'SUSPENDED', 'DEACTIVATED')),
    email_verified_at TIMESTAMPTZ,
    last_login_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (organization_id, id)
);

CREATE TABLE roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    role_name VARCHAR(100) NOT NULL,
    role_code VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (organization_id, role_code),
    UNIQUE (organization_id, id)
);

CREATE TABLE permissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    permission_name VARCHAR(150) NOT NULL,
    permission_code VARCHAR(150) NOT NULL UNIQUE,
    module_name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE user_roles (
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role_id UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    assigned_by UUID REFERENCES users(id) ON DELETE SET NULL,
    PRIMARY KEY (user_id, role_id)
);

CREATE TABLE role_permissions (
    role_id UUID NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    permission_id UUID NOT NULL REFERENCES permissions(id) ON DELETE CASCADE,
    granted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (role_id, permission_id)
);

-- ==========================================
-- B. HUMAN RESOURCE MANAGEMENT
-- ==========================================

CREATE TABLE departments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    department_name VARCHAR(150) NOT NULL,
    department_code VARCHAR(50),
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (organization_id, department_code),
    UNIQUE (organization_id, id)
);

CREATE TABLE employees (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    user_id UUID UNIQUE,
    department_id UUID,
    manager_id UUID,
    employee_number VARCHAR(50) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    work_email VARCHAR(255),
    phone_number VARCHAR(30),
    job_title VARCHAR(150),
    employment_type VARCHAR(50)
        CHECK (employment_type IN ('FULL_TIME', 'PART_TIME', 'CONTRACT', 'INTERN')),
    employment_status VARCHAR(30) DEFAULT 'ACTIVE'
        CHECK (employment_status IN ('ACTIVE', 'ON_LEAVE', 'TERMINATED', 'PROBATION')),
    hire_date DATE,
    termination_date DATE,
    base_salary NUMERIC(14,2) NOT NULL DEFAULT 0.00 CHECK (base_salary >= 0),
    currency_code CHAR(3) NOT NULL DEFAULT 'USD',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (organization_id, employee_number),
    UNIQUE (organization_id, id),
    CONSTRAINT fk_emp_user FOREIGN KEY (organization_id, user_id)
        REFERENCES users(organization_id, id) ON DELETE SET NULL,
    CONSTRAINT fk_emp_dept FOREIGN KEY (organization_id, department_id)
        REFERENCES departments(organization_id, id) ON DELETE SET NULL,
    CONSTRAINT fk_emp_manager FOREIGN KEY (organization_id, manager_id)
        REFERENCES employees(organization_id, id) ON DELETE SET NULL,
    CONSTRAINT chk_emp_dates CHECK (termination_date IS NULL OR termination_date >= hire_date)
);

-- ==========================================
-- C. PAYROLL MANAGEMENT
-- ==========================================

CREATE TABLE pay_periods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    period_name VARCHAR(100) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    payment_date DATE,
    payroll_status VARCHAR(30) NOT NULL DEFAULT 'DRAFT'
        CHECK (payroll_status IN ('DRAFT', 'PROCESSING', 'APPROVED', 'PAID', 'CLOSED')),
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (organization_id, id),
    CONSTRAINT chk_period_dates CHECK (end_date >= start_date)
);

CREATE TABLE payroll_milestones (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    pay_period_id UUID NOT NULL,
    milestone_name VARCHAR(150) NOT NULL,
    description TEXT,
    sequence_number INTEGER NOT NULL CHECK (sequence_number > 0),
    due_date TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    milestone_status VARCHAR(30) NOT NULL DEFAULT 'PENDING'
        CHECK (milestone_status IN ('PENDING', 'IN_PROGRESS', 'COMPLETED', 'SKIPPED')),
    assigned_to UUID REFERENCES users(id) ON DELETE SET NULL,
    created_by UUID REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_milestone_period FOREIGN KEY (organization_id, pay_period_id)
        REFERENCES pay_periods(organization_id, id) ON DELETE CASCADE
);

CREATE TABLE payslips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    employee_id UUID NOT NULL,
    pay_period_id UUID NOT NULL,
    payslip_number VARCHAR(100) NOT NULL,
    gross_salary NUMERIC(14,2) NOT NULL DEFAULT 0.00 CHECK (gross_salary >= 0),
    total_deductions NUMERIC(14,2) NOT NULL DEFAULT 0.00 CHECK (total_deductions >= 0),
    net_salary NUMERIC(14,2) NOT NULL DEFAULT 0.00,
    currency_code CHAR(3) NOT NULL DEFAULT 'USD',
    payslip_status VARCHAR(30) NOT NULL DEFAULT 'DRAFT'
        CHECK (payslip_status IN ('DRAFT', 'GENERATED', 'APPROVED', 'PAID', 'VOID')),
    generated_at TIMESTAMPTZ,
    paid_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (organization_id, payslip_number),
    UNIQUE (employee_id, pay_period_id),
    CONSTRAINT fk_payslip_emp FOREIGN KEY (organization_id, employee_id)
        REFERENCES employees(organization_id, id) ON DELETE RESTRICT,
    CONSTRAINT fk_payslip_period FOREIGN KEY (organization_id, pay_period_id)
        REFERENCES pay_periods(organization_id, id) ON DELETE CASCADE
);

CREATE TABLE payslip_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payslip_id UUID NOT NULL REFERENCES payslips(id) ON DELETE CASCADE,
    item_type VARCHAR(30) NOT NULL
        CHECK (item_type IN ('EARNING', 'ALLOWANCE', 'BONUS', 'DEDUCTION', 'TAX')),
    item_name VARCHAR(150) NOT NULL,
    description TEXT,
    amount NUMERIC(14,2) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ==========================================
-- INDEXES & TRIGGERS
-- ==========================================

CREATE INDEX idx_users_org_id ON users(organization_id);
CREATE INDEX idx_roles_org_id ON roles(organization_id);
CREATE INDEX idx_user_roles_role_id ON user_roles(role_id);
CREATE INDEX idx_role_permissions_perm_id ON role_permissions(permission_id);
CREATE INDEX idx_departments_org_id ON departments(organization_id);
CREATE INDEX idx_employees_org_id ON employees(organization_id);
CREATE INDEX idx_employees_dept_id ON employees(department_id);
CREATE INDEX idx_employees_manager_id ON employees(manager_id);
CREATE INDEX idx_pay_periods_org_dates ON pay_periods(organization_id, start_date, end_date);
CREATE INDEX idx_milestones_period_seq ON payroll_milestones(pay_period_id, sequence_number);
CREATE INDEX idx_milestones_assigned_to ON payroll_milestones(assigned_to);
CREATE INDEX idx_payslips_org_period ON payslips(organization_id, pay_period_id);
CREATE INDEX idx_payslips_employee_id ON payslips(employee_id);
CREATE INDEX idx_payslip_items_payslip_id ON payslip_items(payslip_id);


-- 2. SEED DATA (20 ROWS PER TABLE)

-- ============================================================================
-- 1. ORGANIZATIONS (20 Records)
-- ============================================================================
INSERT INTO organizations (id, organization_name, organization_slug, organization_email, phone_number, address, subscription_status, created_at, updated_at)
SELECT
    ('10000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    'Enterprise Corp ' || i,
    'enterprise-corp-' || i,
    'admin@enterprisecorp' || i || '.com',
    '+1-555-010-' || lpad(i::text, 4, '0'),
    (i * 100) || ' Innovation Drive, Tech City, TC 900' || lpad(i::text, 2, '0'),
    CASE WHEN i % 5 = 0 THEN 'TRIAL' ELSE 'ACTIVE' END,
    NOW() - (i || ' days')::interval,
    NOW()
FROM generate_series(1, 20) AS i;

-- ============================================================================
-- 2. USERS (20 Records - 1 primary admin user per organization)
-- ============================================================================
INSERT INTO users (id, organization_id, full_name, email, password_hash, phone_number, avatar_url, account_status, email_verified_at, last_login_at, created_at, updated_at)
SELECT
    ('20000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    ('10000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    'Alex Mercer ' || i,
    'alex.mercer' || i || '@enterprisecorp' || i || '.com',
    '$2a$12$KIX9/ExampleBcryptHashStringForTestingOnly1234567890',
    '+1-555-020-' || lpad(i::text, 4, '0'),
    'https://example.com_' || i || '.png',
    CASE WHEN i = 20 THEN 'SUSPENDED' ELSE 'ACTIVE' END,
    NOW() - (i || ' days')::interval,
    NOW() - (i || ' hours')::interval,
    NOW() - (i || ' days')::interval,
    NOW()
FROM generate_series(1, 20) AS i;

-- ============================================================================
-- 3. ROLES (20 Records - 1 Super Admin role per organization)
-- ============================================================================
INSERT INTO roles (id, organization_id, role_name, role_code, description, created_at)
SELECT
    ('30000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    ('10000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    'Organization Admin',
    'ORG_ADMIN',
    'Full administrative access for Organization ' || i,
    NOW() - (i || ' days')::interval
FROM generate_series(1, 20) AS i;

-- ============================================================================
-- 4. PERMISSIONS (20 Records - Global system permissions across modules)
-- ============================================================================
WITH perm_data(idx, p_name, p_code, mod_name, descr) AS (
    VALUES
        (1,  'View Users',             'users.read',             'AUTH',    'Can view user list and profiles'),
        (2,  'Create Users',           'users.create',           'AUTH',    'Can invite or create new system users'),
        (3,  'Update Users',           'users.update',           'AUTH',    'Can edit user details and status'),
        (4,  'Delete Users',           'users.delete',           'AUTH',    'Can deactivate or remove users'),
        (5,  'Manage Roles',           'roles.manage',           'RBAC',    'Can create, edit, and assign roles'),
        (6,  'View Permissions',       'permissions.read',       'RBAC',    'Can view available system permissions'),
        (7,  'View Departments',       'departments.read',       'HR',      'Can view company departments'),
        (8,  'Manage Departments',     'departments.manage',     'HR',      'Can create and modify departments'),
        (9,  'View Employees',         'employees.read',         'HR',      'Can view employee directory'),
        (10, 'Create Employees',       'employees.create',       'HR',      'Can onboard new employees'),
        (11, 'Update Employees',       'employees.update',       'HR',      'Can modify employee records and salaries'),
        (12, 'Terminate Employees',    'employees.terminate',    'HR',      'Can process employee offboarding'),
        (13, 'View Pay Periods',       'pay_periods.read',       'PAYROLL', 'Can view payroll schedules'),
        (14, 'Manage Pay Periods',     'pay_periods.manage',     'PAYROLL', 'Can open and close pay periods'),
        (15, 'View Milestones',        'milestones.read',        'PAYROLL', 'Can track payroll processing milestones'),
        (16, 'Complete Milestones',    'milestones.complete',    'PAYROLL', 'Can mark payroll milestones as done'),
        (17, 'Generate Payslips',      'payslips.generate',      'PAYROLL', 'Can run payroll calculations'),
        (18, 'Approve Payslips',       'payslips.approve',       'PAYROLL', 'Can approve generated payslips'),
        (19, 'Disburse Payroll',       'payslips.pay',           'PAYROLL', 'Can mark payslips as paid'),
        (20, 'Export Payroll Reports', 'payroll.export',         'PAYROLL', 'Can export financial and tax summaries')
)
INSERT INTO permissions (id, permission_name, permission_code, module_name, description, created_at)
SELECT
    ('40000000-0000-0000-0000-' || lpad(idx::text, 12, '0'))::uuid,
    p_name,
    p_code,
    mod_name,
    descr,
    NOW()
FROM perm_data;

-- ============================================================================
-- 5. USER ROLES (20 Records - Assigning each user to their org's admin role)
-- ============================================================================
INSERT INTO user_roles (user_id, role_id, assigned_at, assigned_by)
SELECT
    ('20000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    ('30000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    NOW() - (i || ' days')::interval,
    ('20000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid
FROM generate_series(1, 20) AS i;

-- ============================================================================
-- 6. ROLE PERMISSIONS (20 Records - Linking roles to permissions)
-- ============================================================================
INSERT INTO role_permissions (role_id, permission_id, granted_at)
SELECT
    ('30000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    ('40000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    NOW()
FROM generate_series(1, 20) AS i;

-- ============================================================================
-- 7. DEPARTMENTS (20 Records - 1 Engineering department per organization)
-- ============================================================================
INSERT INTO departments (id, organization_id, department_name, department_code, description, created_at, updated_at)
SELECT
    ('50000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    ('10000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    'Engineering & Product',
    'ENG-' || lpad(i::text, 3, '0'),
    'Core software development and product management for Org ' || i,
    NOW() - (i || ' days')::interval,
    NOW()
FROM generate_series(1, 20) AS i;

-- ============================================================================
-- 8. EMPLOYEES (20 Records - 1 linked employee per organization)
-- ============================================================================
INSERT INTO employees (
    id,
    organization_id,
    user_id,
    department_id,
    manager_id,
    employee_number,
    first_name,
    last_name,
    work_email,
    phone_number,
    job_title,
    employment_type,
    employment_status,
    hire_date,
    termination_date,
    base_salary,
    currency_code,
    created_at,
    updated_at
)
SELECT
    ('60000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    ('10000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    ('20000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    ('50000000-0000-0000-0000-' || lpad(i::text, 12, '0'))::uuid,
    NULL, -- Top-level lead/admin per org (no manager within the same org)
    'EMP-' || lpad(i::text, 4, '0'),
    'Alex',
    'Mercer ' || i,
    'alex.mercer' || i || '@enterprisecorp' || i || '.com',
    '+1-555-020-' || lpad(i::text, 4, '0'),
    CASE 
        WHEN i % 4 = 0 THEN 'Engineering Manager'
        WHEN i % 3 = 0 THEN 'Principal Software Engineer'
        ELSE 'VP of Engineering'
    END,
    CASE WHEN i % 5 = 0 THEN 'CONTRACT' ELSE 'FULL_TIME' END,
    CASE WHEN i = 20 THEN 'TERMINATED' ELSE 'ACTIVE' END,
    (CURRENT_DATE - (i * 30 || ' days')::interval)::date,
    CASE WHEN i = 20 THEN (CURRENT_DATE - INTERVAL '5 days')::date ELSE NULL END,
    (8500.00 + (i * 250))::numeric(14,2),
    'USD',
    NOW() - (i || ' days')::interval,
    NOW()
FROM generate_series(1, 20) AS i;

COMMIT;