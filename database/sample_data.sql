-- Sample data for testing the enterprise chatbot
-- This creates realistic test data for all tables

-- Insert departments
INSERT INTO departments (department_name, department_code, budget, location) VALUES
('Information Technology', 'IT', 2500000.00, 'Building A'),
('Human Resources', 'HR', 800000.00, 'Building B'),
('Finance', 'FIN', 1200000.00, 'Building B'),
('Marketing', 'MKT', 1500000.00, 'Building C'),
('Operations', 'OPS', 2000000.00, 'Building A'),
('Research & Development', 'RND', 3000000.00, 'Building D'),
('Sales', 'SALES', 1800000.00, 'Building C'),
('Customer Support', 'SUP', 900000.00, 'Building A');

-- Insert skills
INSERT INTO skills (skill_name, skill_category, skill_description, is_technical) VALUES
('Java', 'Programming', 'Object-oriented programming language', TRUE),
('Python', 'Programming', 'High-level programming language', TRUE),
('JavaScript', 'Programming', 'Web development programming language', TRUE),
('React', 'Frontend', 'JavaScript library for building user interfaces', TRUE),
('Angular', 'Frontend', 'TypeScript-based web application framework', TRUE),
('Node.js', 'Backend', 'JavaScript runtime for server-side development', TRUE),
('PostgreSQL', 'Database', 'Advanced open-source relational database', TRUE),
('MongoDB', 'Database', 'NoSQL document database', TRUE),
('AWS', 'Cloud', 'Amazon Web Services cloud platform', TRUE),
('Docker', 'DevOps', 'Containerization platform', TRUE),
('Kubernetes', 'DevOps', 'Container orchestration system', TRUE),
('Project Management', 'Management', 'Planning and executing projects', FALSE),
('Team Leadership', 'Management', 'Leading and motivating teams', FALSE),
('Communication', 'Soft Skills', 'Effective verbal and written communication', FALSE),
('Problem Solving', 'Soft Skills', 'Analytical thinking and solution finding', FALSE),
('Machine Learning', 'AI/ML', 'Algorithms and statistical models', TRUE),
('Data Analysis', 'Analytics', 'Analyzing and interpreting data', TRUE),
('UI/UX Design', 'Design', 'User interface and experience design', TRUE),
('Agile/Scrum', 'Methodology', 'Agile development methodologies', FALSE),
('API Development', 'Backend', 'RESTful API design and development', TRUE);

-- Insert employees (including managers first)
INSERT INTO employees (employee_code, first_name, last_name, email, hire_date, department_id, job_title, salary, location) VALUES
('EMP001', 'John', 'Smith', 'john.smith@company.com', '2020-01-15', 1, 'IT Director', 150000.00, 'Building A'),
('EMP002', 'Sarah', 'Johnson', 'sarah.johnson@company.com', '2019-03-20', 2, 'HR Director', 130000.00, 'Building B'),
('EMP003', 'Michael', 'Brown', 'michael.brown@company.com', '2021-06-10', 3, 'Finance Director', 140000.00, 'Building B'),
('EMP004', 'Lisa', 'Davis', 'lisa.davis@company.com', '2020-09-05', 4, 'Marketing Director', 135000.00, 'Building C'),
('EMP005', 'David', 'Wilson', 'david.wilson@company.com', '2022-02-01', 1, 'Senior Software Engineer', 95000.00, 'Building A'),
('EMP006', 'Emily', 'Taylor', 'emily.taylor@company.com', '2021-11-15', 1, 'Frontend Developer', 75000.00, 'Building A'),
('EMP007', 'James', 'Anderson', 'james.anderson@company.com', '2023-01-10', 1, 'Backend Developer', 80000.00, 'Building A'),
('EMP008', 'Jennifer', 'Martinez', 'jennifer.martinez@company.com', '2022-05-20', 2, 'HR Specialist', 60000.00, 'Building B'),
('EMP009', 'Robert', 'Garcia', 'robert.garcia@company.com', '2021-08-30', 3, 'Financial Analyst', 70000.00, 'Building B'),
('EMP010', 'Michelle', 'Rodriguez', 'michelle.rodriguez@company.com', '2022-12-01', 4, 'Marketing Specialist', 65000.00, 'Building C'),
('EMP011', 'Christopher', 'Lee', 'christopher.lee@company.com', '2023-03-15', 1, 'DevOps Engineer', 85000.00, 'Building A'),
('EMP012', 'Amanda', 'White', 'amanda.white@company.com', '2021-04-25', 6, 'Data Scientist', 90000.00, 'Building D'),
('EMP013', 'Daniel', 'Harris', 'daniel.harris@company.com', '2022-07-12', 6, 'Research Engineer', 88000.00, 'Building D'),
('EMP014', 'Jessica', 'Clark', 'jessica.clark@company.com', '2023-02-28', 7, 'Sales Representative', 55000.00, 'Building C'),
('EMP015', 'Matthew', 'Lewis', 'matthew.lewis@company.com', '2021-10-18', 8, 'Support Specialist', 50000.00, 'Building A');

-- Update managers
UPDATE employees SET manager_id = 1 WHERE employee_id IN (5, 6, 7, 11);
UPDATE employees SET manager_id = 2 WHERE employee_id = 8;
UPDATE employees SET manager_id = 3 WHERE employee_id = 9;
UPDATE employees SET manager_id = 4 WHERE employee_id = 10;

-- Update department heads
UPDATE departments SET department_head_id = 1 WHERE department_id = 1;
UPDATE departments SET department_head_id = 2 WHERE department_id = 2;
UPDATE departments SET department_head_id = 3 WHERE department_id = 3;
UPDATE departments SET department_head_id = 4 WHERE department_id = 4;

-- Insert employee skills
INSERT INTO employee_skills (employee_id, skill_id, proficiency_level, years_of_experience, certified) VALUES
-- John Smith (IT Director)
(1, 1, 'EXPERT', 15, TRUE),
(1, 12, 'EXPERT', 20, TRUE),
(1, 13, 'ADVANCED', 10, FALSE),
(1, 19, 'ADVANCED', 8, TRUE),

-- David Wilson (Senior Software Engineer)
(5, 1, 'EXPERT', 10, TRUE),
(5, 2, 'ADVANCED', 8, FALSE),
(5, 3, 'ADVANCED', 6, FALSE),
(5, 7, 'EXPERT', 12, TRUE),
(5, 20, 'ADVANCED', 5, FALSE),

-- Emily Taylor (Frontend Developer)
(6, 3, 'EXPERT', 5, TRUE),
(6, 4, 'EXPERT', 4, FALSE),
(6, 5, 'ADVANCED', 3, FALSE),
(6, 18, 'INTERMEDIATE', 2, FALSE),

-- James Anderson (Backend Developer)
(7, 1, 'ADVANCED', 4, FALSE),
(7, 6, 'EXPERT', 3, FALSE),
(7, 7, 'ADVANCED', 5, FALSE),
(7, 20, 'EXPERT', 4, TRUE),

-- Christopher Lee (DevOps Engineer)
(11, 9, 'EXPERT', 6, TRUE),
(11, 10, 'EXPERT', 4, TRUE),
(11, 11, 'ADVANCED', 3, FALSE),
(11, 2, 'INTERMEDIATE', 2, FALSE),

-- Amanda White (Data Scientist)
(12, 2, 'EXPERT', 7, TRUE),
(12, 16, 'EXPERT', 5, TRUE),
(12, 17, 'EXPERT', 6, FALSE),
(12, 8, 'INTERMEDIATE', 3, FALSE),

-- Add more skills for other employees
(8, 14, 'EXPERT', 8, FALSE),
(8, 12, 'ADVANCED', 5, FALSE),
(9, 17, 'EXPERT', 6, TRUE),
(9, 14, 'ADVANCED', 4, FALSE),
(10, 14, 'EXPERT', 5, FALSE),
(10, 18, 'INTERMEDIATE', 2, FALSE);

-- Insert projects
INSERT INTO projects (project_name, project_code, project_description, start_date, end_date, project_status, budget, department_id, project_manager_id) VALUES
('Enterprise Web Portal', 'EWP2024', 'New customer-facing web portal with modern UI', '2024-01-01', '2024-06-30', 'ACTIVE', 500000.00, 1, 1),
('HR Management System', 'HRMS2024', 'Internal HR management and employee self-service portal', '2024-02-15', '2024-08-15', 'ACTIVE', 300000.00, 1, 5),
('Data Analytics Platform', 'DAP2024', 'Business intelligence and analytics dashboard', '2024-03-01', '2024-09-30', 'PLANNING', 750000.00, 6, 12),
('Mobile App Development', 'MAD2024', 'Customer mobile application for iOS and Android', '2024-04-01', '2024-12-31', 'PLANNING', 400000.00, 1, 5),
('Cloud Migration', 'CM2024', 'Migration of legacy systems to AWS cloud', '2023-10-01', '2024-05-31', 'ACTIVE', 600000.00, 1, 11);

-- Insert employee project assignments
INSERT INTO employee_projects (employee_id, project_id, role_in_project, allocation_percentage, start_date, end_date) VALUES
-- Enterprise Web Portal team
(5, 1, 'Technical Lead', 80, '2024-01-01', '2024-06-30'),
(6, 1, 'Frontend Developer', 100, '2024-01-01', '2024-06-30'),
(7, 1, 'Backend Developer', 100, '2024-01-01', '2024-06-30'),

-- HR Management System team
(5, 2, 'Project Manager', 20, '2024-02-15', '2024-08-15'),
(6, 2, 'UI/UX Developer', 50, '2024-03-01', '2024-08-15'),
(7, 2, 'Backend Developer', 75, '2024-02-15', '2024-08-15'),

-- Data Analytics Platform team
(12, 3, 'Data Science Lead', 100, '2024-03-01', '2024-09-30'),
(13, 3, 'Research Engineer', 90, '2024-03-01', '2024-09-30'),

-- Cloud Migration team
(11, 5, 'DevOps Lead', 100, '2023-10-01', '2024-05-31'),
(5, 5, 'Technical Consultant', 30, '2023-10-01', '2024-05-31');

-- Insert performance metrics
INSERT INTO performance_metrics (employee_id, evaluation_period, overall_rating, technical_rating, communication_rating, leadership_rating, goals_achieved, total_goals, evaluated_by, evaluation_date) VALUES
(5, 'Q4_2023', 4.5, 4.8, 4.2, 4.6, 8, 10, 1, '2024-01-15'),
(6, 'Q4_2023', 4.2, 4.5, 4.0, 3.8, 7, 8, 1, '2024-01-15'),
(7, 'Q4_2023', 4.0, 4.2, 3.8, 3.5, 6, 8, 1, '2024-01-15'),
(11, 'Q4_2023', 4.6, 4.8, 4.4, 4.5, 9, 10, 1, '2024-01-15'),
(12, 'Q4_2023', 4.8, 4.9, 4.6, 4.5, 10, 10, 1, '2024-01-15'),
(8, 'Q4_2023', 4.1, 3.8, 4.5, 4.0, 7, 9, 2, '2024-01-15'),
(9, 'Q4_2023', 4.3, 4.4, 4.1, 3.9, 8, 9, 3, '2024-01-15'),
(10, 'Q4_2023', 4.0, 3.9, 4.2, 3.8, 6, 8, 4, '2024-01-15');

-- Insert training records
INSERT INTO training_records (employee_id, training_name, training_provider, training_type, start_date, completion_date, status, cost, skill_id, certification_earned, certificate_number) VALUES
(5, 'AWS Solutions Architect', 'Amazon', 'CERTIFICATION', '2023-10-01', '2023-11-15', 'COMPLETED', 300.00, 9, TRUE, 'AWS-SA-2023-001'),
(6, 'React Advanced Patterns', 'Tech Academy', 'EXTERNAL', '2023-09-15', '2023-10-30', 'COMPLETED', 500.00, 4, FALSE, NULL),
(7, 'Node.js Performance Optimization', 'Tech Academy', 'EXTERNAL', '2023-11-01', '2023-12-15', 'COMPLETED', 400.00, 6, FALSE, NULL),
(11, 'Kubernetes Administration', 'Linux Foundation', 'CERTIFICATION', '2024-01-15', '2024-03-01', 'COMPLETED', 375.00, 11, TRUE, 'CKA-2024-001'),
(12, 'Machine Learning with Python', 'Data Science Institute', 'EXTERNAL', '2023-08-01', '2023-09-30', 'COMPLETED', 800.00, 16, TRUE, 'ML-PY-2023-001'),
(8, 'Leadership Development Program', 'Internal', 'INTERNAL', '2024-02-01', '2024-04-30', 'IN_PROGRESS', 0.00, 13, FALSE, NULL),
(9, 'Advanced Excel for Finance', 'Finance Academy', 'EXTERNAL', '2023-12-01', '2024-01-15', 'COMPLETED', 250.00, 17, FALSE, NULL);

-- Insert attendance records (sample for recent dates)
INSERT INTO attendance_records (employee_id, work_date, clock_in_time, clock_out_time, total_hours, overtime_hours, work_from_home, attendance_status) VALUES
-- Sample attendance for David Wilson (employee_id = 5)
(5, '2024-01-15', '09:00:00', '17:30:00', 8.5, 0.5, FALSE, 'PRESENT'),
(5, '2024-01-16', '08:45:00', '17:15:00', 8.5, 0.5, FALSE, 'PRESENT'),
(5, '2024-01-17', '09:15:00', '18:00:00', 8.75, 0.75, TRUE, 'PRESENT'),
(5, '2024-01-18', '09:00:00', '17:00:00', 8.0, 0.0, FALSE, 'PRESENT'),
(5, '2024-01-19', '09:30:00', '17:30:00', 8.0, 0.0, TRUE, 'PRESENT'),

-- Sample attendance for Emily Taylor (employee_id = 6)
(6, '2024-01-15', '09:00:00', '17:00:00', 8.0, 0.0, FALSE, 'PRESENT'),
(6, '2024-01-16', '09:15:00', '17:15:00', 8.0, 0.0, TRUE, 'PRESENT'),
(6, '2024-01-17', '09:00:00', '17:30:00', 8.5, 0.5, FALSE, 'PRESENT'),
(6, '2024-01-18', NULL, NULL, 0.0, 0.0, FALSE, 'ABSENT'),
(6, '2024-01-19', '10:00:00', '18:00:00', 8.0, 0.0, TRUE, 'PRESENT');
