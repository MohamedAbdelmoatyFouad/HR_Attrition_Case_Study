/* ============================================================
   HR Attrition Analytics - 02_view.sql
   One view that carries every derived field, so SQL checks and
   Power BI visuals share the same definition of a leaver and of
   every band. Bands live here, not in DAX.
   ============================================================ */

USE HR_Analytics;
GO

CREATE OR ALTER VIEW dbo.vw_employees
AS
SELECT
    e.employee_id,
    e.company_id,
    e.company_name,
    e.industry,
    e.city,
    e.company_size,
    e.remote_policy,
    e.gender,
    e.age,
    e.education_level,
    e.department,
    e.job_level,
    e.years_experience,
    e.monthly_salary_egp,
    e.hire_date,
    e.tenure_years,
    e.work_mode,
    e.overtime_hours_month,
    e.performance_rating,
    e.job_satisfaction,
    e.left_company,

    /* The only definition of a leaver in the project */
    CASE WHEN e.left_company = 'Yes' THEN 1 ELSE 0 END AS is_leaver,

    CASE
        WHEN e.age BETWEEN 18 AND 24 THEN '18-24'
        WHEN e.age BETWEEN 25 AND 29 THEN '25-29'
        WHEN e.age BETWEEN 30 AND 34 THEN '30-34'
        WHEN e.age BETWEEN 35 AND 39 THEN '35-39'
        WHEN e.age BETWEEN 40 AND 49 THEN '40-49'
        WHEN e.age >= 50             THEN '50+'
    END AS age_band,

    CASE
        WHEN e.tenure_years <= 1  THEN '<= 1 year'
        WHEN e.tenure_years <= 2  THEN '1-2 years'
        WHEN e.tenure_years <= 4  THEN '2-4 years'
        WHEN e.tenure_years <= 6  THEN '4-6 years'
        WHEN e.tenure_years <= 10 THEN '6-10 years'
        ELSE                           '10+ years'
    END AS tenure_band,

    CASE
        WHEN e.job_satisfaction IS NULL THEN NULL
        WHEN e.job_satisfaction <= 2    THEN '1-2'
        WHEN e.job_satisfaction <= 4    THEN '3-4'
        WHEN e.job_satisfaction <= 6    THEN '5-6'
        WHEN e.job_satisfaction <= 8    THEN '7-8'
        ELSE                                 '9-10'
    END AS satisfaction_band,

    /* The one segment that is top-two on both rate and cost */
    CASE
        WHEN e.job_level = 'Junior' AND e.tenure_years <= 1 THEN 'Junior, first year'
        ELSE 'Other'
    END AS segment
FROM dbo.employees_full AS e;
GO

/* Sanity checks - these are the numbers the dashboard must show */
-- SELECT COUNT(*) AS headcount, SUM(is_leaver) AS leavers,
--        CAST(100.0 * SUM(is_leaver) / COUNT(*) AS DECIMAL(5,2)) AS attrition_pct
-- FROM dbo.vw_employees;                        -- 3000 / 458 / 15.27

-- SELECT age_band, COUNT(*) AS n, SUM(is_leaver) AS leavers,
--        CAST(100.0 * SUM(is_leaver) / COUNT(*) AS DECIMAL(5,1)) AS attrition_pct
-- FROM dbo.vw_employees GROUP BY age_band ORDER BY MIN(age);   -- 27.9 down to 1.4

-- SELECT job_level, CAST(100.0 * SUM(is_leaver) / COUNT(*) AS DECIMAL(5,1)) AS attrition_pct
-- FROM dbo.vw_employees GROUP BY job_level;     -- Junior 26.4 / Mid 19.0 / Senior 11.4 / Manager 5.9
