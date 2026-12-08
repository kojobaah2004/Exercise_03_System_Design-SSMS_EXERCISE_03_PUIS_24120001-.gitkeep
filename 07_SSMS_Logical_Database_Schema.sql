-- Pentecost University Student Service Management System (SSMS)
-- Logical Database Schema (3NF) - PostgreSQL / MySQL Compatible DDL

CREATE TABLE users (
    user_id UUID PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(30) NOT NULL CHECK (role IN ('STUDENT', 'OFFICER', 'SUPERVISOR', 'ADMIN')),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE students (
    student_record_id UUID PRIMARY KEY,
    user_id UUID NOT NULL UNIQUE REFERENCES users(user_id) ON DELETE CASCADE,
    student_id_number VARCHAR(30) NOT NULL UNIQUE,
    programme VARCHAR(100) NOT NULL,
    academic_level INT NOT NULL CHECK (academic_level IN (100, 200, 300, 400)),
    phone_number VARCHAR(20) NOT NULL
);

CREATE TABLE departments (
    department_id UUID PRIMARY KEY,
    department_code VARCHAR(20) NOT NULL UNIQUE,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE department_staff (
    staff_record_id UUID PRIMARY KEY,
    user_id UUID NOT NULL UNIQUE REFERENCES users(user_id) ON DELETE CASCADE,
    department_id UUID NOT NULL REFERENCES departments(department_id) ON DELETE RESTRICT,
    staff_id_number VARCHAR(30) NOT NULL UNIQUE,
    job_title VARCHAR(80) NOT NULL,
    is_supervisor BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE service_categories (
    category_id UUID PRIMARY KEY,
    department_id UUID NOT NULL REFERENCES departments(department_id) ON DELETE CASCADE,
    category_name VARCHAR(100) NOT NULL,
    sla_hours INT NOT NULL DEFAULT 48 CHECK (sla_hours > 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    UNIQUE (department_id, category_name)
);

CREATE TABLE service_requests (
    request_id UUID PRIMARY KEY,
    reference_number VARCHAR(30) NOT NULL UNIQUE,
    student_record_id UUID NOT NULL REFERENCES students(student_record_id) ON DELETE RESTRICT,
    department_id UUID NOT NULL REFERENCES departments(department_id) ON DELETE RESTRICT,
    category_id UUID NOT NULL REFERENCES service_categories(category_id) ON DELETE RESTRICT,
    assigned_officer_id UUID NULL REFERENCES users(user_id) ON DELETE SET NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    priority VARCHAR(20) NOT NULL DEFAULT 'MEDIUM' CHECK (priority IN ('LOW', 'MEDIUM', 'HIGH', 'URGENT')),
    current_status VARCHAR(25) NOT NULL DEFAULT 'SUBMITTED' CHECK (
        current_status IN ('SUBMITTED', 'IN_REVIEW', 'ASSIGNED', 'IN_PROGRESS', 'PENDING_INFO', 'RESOLVED', 'CLOSED', 'REJECTED')
    ),
    submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP NULL
);

CREATE TABLE request_assignments (
    assignment_id UUID PRIMARY KEY,
    request_id UUID NOT NULL REFERENCES service_requests(request_id) ON DELETE CASCADE,
    officer_user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    assigned_by_user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reassignment_reason TEXT NULL
);

CREATE TABLE request_statuses (
    status_history_id UUID PRIMARY KEY,
    request_id UUID NOT NULL REFERENCES service_requests(request_id) ON DELETE CASCADE,
    changed_by_user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    previous_status VARCHAR(25) NULL,
    new_status VARCHAR(25) NOT NULL,
    remarks TEXT NULL,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE attachments (
    attachment_id UUID PRIMARY KEY,
    request_id UUID NOT NULL REFERENCES service_requests(request_id) ON DELETE CASCADE,
    file_name VARCHAR(255) NOT NULL,
    file_type VARCHAR(50) NOT NULL,
    file_size_bytes BIGINT NOT NULL CHECK (file_size_bytes > 0 AND file_size_bytes <= 10485760),
    storage_url TEXT NOT NULL,
    uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE notifications (
    notification_id UUID PRIMARY KEY,
    recipient_user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    request_id UUID NOT NULL REFERENCES service_requests(request_id) ON DELETE CASCADE,
    channel VARCHAR(20) NOT NULL CHECK (channel IN ('EMAIL', 'SMS', 'IN_APP')),
    subject VARCHAR(150) NOT NULL,
    message_body TEXT NOT NULL,
    is_sent BOOLEAN NOT NULL DEFAULT FALSE,
    sent_at TIMESTAMP NULL
);

CREATE TABLE audit_logs (
    log_id UUID PRIMARY KEY,
    actor_user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE RESTRICT,
    action_type VARCHAR(60) NOT NULL,
    entity_name VARCHAR(60) NOT NULL,
    entity_id UUID NOT NULL,
    details TEXT NULL,
    ip_address VARCHAR(45) NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
