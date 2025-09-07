-- Enterprise Employee Database Schema
-- Optimized for analytics and reporting with normalized structure

-- Core employee information table
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    employee_code VARCHAR(20) UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    hire_date DATE NOT NULL,
    employment_status VARCHAR(20) DEFAULT 'ACTIVE',
    department_id INTEGER,
    manager_id INTEGER,
    job_title VARCHAR(200),
    salary DECIMAL(15,2),
    location VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(department_id),
    FOREIGN KEY (manager_id) REFERENCES employees(employee_id)
);

-- Departments table
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    department_code VARCHAR(10) UNIQUE,
    parent_department_id INTEGER,
    department_head_id INTEGER,
    budget DECIMAL(15,2),
    location VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_department_id) REFERENCES departments(department_id),
    FOREIGN KEY (department_head_id) REFERENCES employees(employee_id)
);

-- Skills master table
CREATE TABLE skills (
    skill_id SERIAL PRIMARY KEY,
    skill_name VARCHAR(200) NOT NULL UNIQUE,
    skill_category VARCHAR(100),
    skill_description TEXT,
    is_technical BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Employee skills mapping
CREATE TABLE employee_skills (
    employee_skill_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,
    proficiency_level VARCHAR(20) DEFAULT 'BEGINNER', -- BEGINNER, INTERMEDIATE, ADVANCED, EXPERT
    years_of_experience INTEGER DEFAULT 0,
    certified BOOLEAN DEFAULT FALSE,
    last_used_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id),
    UNIQUE(employee_id, skill_id)
);

-- Projects table
CREATE TABLE projects (
    project_id SERIAL PRIMARY KEY,
    project_name VARCHAR(200) NOT NULL,
    project_code VARCHAR(20) UNIQUE,
    project_description TEXT,
    start_date DATE,
    end_date DATE,
    project_status VARCHAR(20) DEFAULT 'ACTIVE', -- PLANNING, ACTIVE, COMPLETED, CANCELLED
    budget DECIMAL(15,2),
    department_id INTEGER,
    project_manager_id INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(department_id),
    FOREIGN KEY (project_manager_id) REFERENCES employees(employee_id)
);

-- Employee project assignments
CREATE TABLE employee_projects (
    assignment_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL,
    project_id INTEGER NOT NULL,
    role_in_project VARCHAR(100),
    allocation_percentage INTEGER DEFAULT 100,
    start_date DATE NOT NULL,
    end_date DATE,
    billable_hours DECIMAL(8,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (project_id) REFERENCES projects(project_id)
);

-- Performance metrics table
CREATE TABLE performance_metrics (
    metric_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL,
    evaluation_period VARCHAR(20), -- Q1_2024, Q2_2024, ANNUAL_2024
    overall_rating DECIMAL(3,2), -- 1.00 to 5.00
    technical_rating DECIMAL(3,2),
    communication_rating DECIMAL(3,2),
    leadership_rating DECIMAL(3,2),
    goals_achieved INTEGER DEFAULT 0,
    total_goals INTEGER DEFAULT 0,
    feedback TEXT,
    evaluated_by INTEGER,
    evaluation_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (evaluated_by) REFERENCES employees(employee_id)
);

-- Training and certification records
CREATE TABLE training_records (
    training_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL,
    training_name VARCHAR(200) NOT NULL,
    training_provider VARCHAR(200),
    training_type VARCHAR(50), -- INTERNAL, EXTERNAL, CERTIFICATION, CONFERENCE
    start_date DATE,
    completion_date DATE,
    status VARCHAR(20) DEFAULT 'ENROLLED', -- ENROLLED, IN_PROGRESS, COMPLETED, CANCELLED
    cost DECIMAL(10,2),
    skill_id INTEGER,
    certification_earned BOOLEAN DEFAULT FALSE,
    certificate_number VARCHAR(100),
    expiry_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id)
);

-- Attendance and time tracking
CREATE TABLE attendance_records (
    attendance_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL,
    work_date DATE NOT NULL,
    clock_in_time TIME,
    clock_out_time TIME,
    total_hours DECIMAL(4,2),
    overtime_hours DECIMAL(4,2) DEFAULT 0,
    break_hours DECIMAL(4,2) DEFAULT 0,
    work_from_home BOOLEAN DEFAULT FALSE,
    attendance_status VARCHAR(20) DEFAULT 'PRESENT', -- PRESENT, ABSENT, PARTIAL, LEAVE
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    UNIQUE(employee_id, work_date)
);

-- Create indexes for better query performance
CREATE INDEX idx_employees_department ON employees(department_id);
CREATE INDEX idx_employees_manager ON employees(manager_id);
CREATE INDEX idx_employees_status ON employees(employment_status);
CREATE INDEX idx_employee_skills_employee ON employee_skills(employee_id);
CREATE INDEX idx_employee_skills_skill ON employee_skills(skill_id);
CREATE INDEX idx_employee_skills_proficiency ON employee_skills(proficiency_level);
CREATE INDEX idx_employee_projects_employee ON employee_projects(employee_id);
CREATE INDEX idx_employee_projects_project ON employee_projects(project_id);
CREATE INDEX idx_performance_metrics_employee ON performance_metrics(employee_id);
CREATE INDEX idx_performance_metrics_period ON performance_metrics(evaluation_period);
CREATE INDEX idx_training_records_employee ON training_records(employee_id);
CREATE INDEX idx_training_records_skill ON training_records(skill_id);
CREATE INDEX idx_attendance_employee_date ON attendance_records(employee_id, work_date);

-- Create views for common queries
CREATE VIEW employee_details AS
SELECT 
    e.employee_id,
    e.employee_code,
    e.first_name || ' ' || e.last_name AS full_name,
    e.email,
    e.job_title,
    d.department_name,
    m.first_name || ' ' || m.last_name AS manager_name,
    e.employment_status,
    e.hire_date,
    e.salary,
    e.location
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id
LEFT JOIN employees m ON e.manager_id = m.employee_id;

CREATE VIEW employee_skill_summary AS
SELECT 
    e.employee_id,
    e.first_name || ' ' || e.last_name AS full_name,
    s.skill_name,
    s.skill_category,
    es.proficiency_level,
    es.years_of_experience,
    es.certified
FROM employees e
JOIN employee_skills es ON e.employee_id = es.employee_id
JOIN skills s ON es.skill_id = s.skill_id
WHERE e.employment_status = 'ACTIVE';

CREATE VIEW project_team_summary AS
SELECT 
    p.project_name,
    p.project_status,
    e.first_name || ' ' || e.last_name AS team_member,
    ep.role_in_project,
    ep.allocation_percentage
FROM projects p
JOIN employee_projects ep ON p.project_id = ep.project_id
JOIN employees e ON ep.employee_id = e.employee_id
WHERE p.project_status = 'ACTIVE';

-- Set up read-only user for chatbot
-- CREATE USER chatbot_reader WITH PASSWORD 'secure_password_here';
-- GRANT CONNECT ON DATABASE enterprise_db TO chatbot_reader;
-- GRANT USAGE ON SCHEMA public TO chatbot_reader;
-- GRANT SELECT ON ALL TABLES IN SCHEMA public TO chatbot_reader;
-- GRANT SELECT ON ALL SEQUENCES IN SCHEMA public TO chatbot_reader;
