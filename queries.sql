-- =====================================================================
-- PROJECT: Attrition Cost Model & Retention Risk Flagging (HR Analytics)
-- Standard ANSI SQL — runs on PostgreSQL, MySQL 8+, SQLite 3.25+
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. ATTRITION RATE BY DEPARTMENT
-- ---------------------------------------------------------------------
SELECT
    department,
    COUNT(*)                                                          AS headcount,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END)                 AS attritions,
    ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct
FROM employees
GROUP BY department
ORDER BY attrition_rate_pct DESC;


-- ---------------------------------------------------------------------
-- 2. ATTRITION RATE BY TENURE BUCKET
-- Business question: "Are we losing people early (onboarding problem)
-- or later (growth/ceiling problem)?"
-- ---------------------------------------------------------------------
SELECT
    CASE
        WHEN years_at_company <= 1 THEN '0-1 yrs'
        WHEN years_at_company <= 3 THEN '2-3 yrs'
        WHEN years_at_company <= 6 THEN '4-6 yrs'
        ELSE '7+ yrs'
    END AS tenure_bucket,
    COUNT(*)                                                          AS headcount,
    ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct
FROM employees
GROUP BY tenure_bucket
ORDER BY MIN(years_at_company);


-- ---------------------------------------------------------------------
-- 3. OVERTIME & SATISFACTION AS ATTRITION DRIVERS
-- Business question: "Which factors actually correlate with leaving?"
-- ---------------------------------------------------------------------
SELECT
    over_time,
    COUNT(*)                                                          AS headcount,
    ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct
FROM employees
GROUP BY over_time;

SELECT
    job_satisfaction,
    COUNT(*)                                                          AS headcount,
    ROUND(100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS attrition_rate_pct
FROM employees
GROUP BY job_satisfaction
ORDER BY job_satisfaction;


-- ---------------------------------------------------------------------
-- 4. COST OF ATTRITION — by department
-- Assumption: replacing an employee costs ~50% of their annual salary
-- (a conservative figure within the commonly cited 50%-200% range for
-- recruiting, onboarding, lost productivity, and training cost — see
-- README for sourcing notes). This turns a headcount number into a
-- dollar number leadership actually reacts to.
-- ---------------------------------------------------------------------
SELECT
    department,
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END)                          AS attritions,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN monthly_income * 12 * 0.5 ELSE 0 END), 0) AS estimated_annual_cost_usd
FROM employees
GROUP BY department
ORDER BY estimated_annual_cost_usd DESC;

-- Company-wide total
SELECT
    SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END)                          AS total_attritions,
    ROUND(SUM(CASE WHEN attrition = 'Yes' THEN monthly_income * 12 * 0.5 ELSE 0 END), 0) AS total_estimated_annual_cost_usd
FROM employees;


-- ---------------------------------------------------------------------
-- 5. RISK FLAGGING — rule-based "poor man's model" on CURRENT employees
-- Business question: "Of the people still here, who looks like the
-- employees who already left?"
-- This is intentionally simple (CASE WHEN logic, not ML) — it's the
-- kind of thing an analyst ships in week one, before a data scientist
-- builds a real model on top of it.
-- ---------------------------------------------------------------------
SELECT
    employee_id,
    department,
    job_role,
    over_time,
    job_satisfaction,
    work_life_balance,
    years_at_company,
    CASE
        WHEN over_time = 'Yes' AND job_satisfaction <= 2 AND work_life_balance <= 2 THEN 'High'
        WHEN over_time = 'Yes' AND (job_satisfaction <= 2 OR work_life_balance <= 2) THEN 'Medium'
        WHEN job_satisfaction <= 2 AND years_at_company <= 1 THEN 'Medium'
        ELSE 'Low'
    END AS attrition_risk_tier
FROM employees
WHERE attrition = 'No'    -- only flag people still employed
ORDER BY attrition_risk_tier, years_at_company;


-- ---------------------------------------------------------------------
-- 6. RISK TIER SUMMARY — how many current employees fall into each tier
-- ---------------------------------------------------------------------
WITH risk AS (
    SELECT
        CASE
            WHEN over_time = 'Yes' AND job_satisfaction <= 2 AND work_life_balance <= 2 THEN 'High'
            WHEN over_time = 'Yes' AND (job_satisfaction <= 2 OR work_life_balance <= 2) THEN 'Medium'
            WHEN job_satisfaction <= 2 AND years_at_company <= 1 THEN 'Medium'
            ELSE 'Low'
        END AS risk_tier
    FROM employees
    WHERE attrition = 'No'
)
SELECT
    risk_tier,
    COUNT(*)                                                AS current_employees,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM employees WHERE attrition = 'No'), 1) AS pct_of_active_workforce
FROM risk
GROUP BY risk_tier
ORDER BY current_employees DESC;


-- ---------------------------------------------------------------------
-- 7. INCOME vs. ATTRITION — are we losing people we underpay?
-- ---------------------------------------------------------------------
SELECT
    department,
    ROUND(AVG(CASE WHEN attrition = 'Yes' THEN monthly_income END), 0) AS avg_income_left,
    ROUND(AVG(CASE WHEN attrition = 'No'  THEN monthly_income END), 0) AS avg_income_stayed
FROM employees
GROUP BY department;
