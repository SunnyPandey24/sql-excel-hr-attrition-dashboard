DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    employee_id                INTEGER PRIMARY KEY,
    age                        INTEGER NOT NULL,
    gender                     TEXT NOT NULL,
    department                 TEXT NOT NULL,
    job_role                   TEXT NOT NULL,
    marital_status             TEXT NOT NULL,
    monthly_income             INTEGER NOT NULL,
    years_at_company           INTEGER NOT NULL,
    distance_from_home         INTEGER NOT NULL,
    over_time                  TEXT NOT NULL CHECK (over_time IN ('Yes','No')),
    job_satisfaction           INTEGER NOT NULL CHECK (job_satisfaction BETWEEN 1 AND 4),
    work_life_balance          INTEGER NOT NULL CHECK (work_life_balance BETWEEN 1 AND 4),
    environment_satisfaction   INTEGER NOT NULL CHECK (environment_satisfaction BETWEEN 1 AND 4),
    num_companies_worked       INTEGER NOT NULL,
    years_since_last_promotion INTEGER NOT NULL,
    attrition                  TEXT NOT NULL CHECK (attrition IN ('Yes','No'))
);

CREATE INDEX idx_emp_dept ON employees(department);
CREATE INDEX idx_emp_attrition ON employees(attrition);
