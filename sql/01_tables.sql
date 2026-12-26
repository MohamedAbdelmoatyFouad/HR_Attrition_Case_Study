/* ============================================================
   HR Attrition Analytics - 01_tables.sql
   Schema for the three source tables.
   Run against a fresh database (the script creates it if missing).
   ============================================================ */

IF DB_ID('HR_Analytics') IS NULL
    CREATE DATABASE HR_Analytics;
GO
USE HR_Analytics;
GO

/* Re-runnable: drop in dependency order */
DROP TABLE IF EXISTS dbo.employees_full;
DROP TABLE IF EXISTS dbo.employees;
DROP TABLE IF EXISTS dbo.companies;
GO

CREATE TABLE dbo.companies (
    company_id      INT            NOT NULL CONSTRAINT PK_companies PRIMARY KEY,
    company_name    NVARCHAR(100)  NOT NULL,
    industry        NVARCHAR(60)   NOT NULL,
    city            NVARCHAR(60)   NOT NULL,
    founded_year    SMALLINT       NOT NULL,
    company_size    NVARCHAR(20)   NOT NULL,   -- Small / Medium / Large
    remote_policy   NVARCHAR(30)   NOT NULL
);
GO

CREATE TABLE dbo.employees (
    employee_id           INT            NOT NULL CONSTRAINT PK_employees PRIMARY KEY,
    full_name             NVARCHAR(100)  NOT NULL,
    company_id            INT            NOT NULL,
    gender                NVARCHAR(10)   NOT NULL,
    age                   TINYINT        NOT NULL,
    education_level       NVARCHAR(30)   NOT NULL,
    department            NVARCHAR(40)   NOT NULL,
    job_level             NVARCHAR(20)   NOT NULL,
    years_experience      TINYINT        NOT NULL,
    monthly_salary_egp    INT            NOT NULL,
    hire_date             DATE           NOT NULL,
    tenure_years          DECIMAL(4,1)   NOT NULL,
    work_mode             NVARCHAR(15)   NOT NULL,
    overtime_hours_month  DECIMAL(4,1)   NULL,
    job_satisfaction      DECIMAL(4,1)   NULL,
    performance_rating    DECIMAL(3,1)   NULL,
    job_satisfaction      TINYINT        NULL,
    left_company          NVARCHAR(3)    NOT NULL,  -- Yes / No
    CONSTRAINT FK_employees_companies
        FOREIGN KEY (company_id) REFERENCES dbo.companies (company_id)
);
GO

/* Same 3,000 employees, already joined to their company attributes.
   Kept as its own table because the source export ships it that way. */
CREATE TABLE dbo.employees_full (
    employee_id           INT            NOT NULL CONSTRAINT PK_employees_full PRIMARY KEY,
    full_name             NVARCHAR(100)  NOT NULL,
    company_id            INT            NOT NULL,
    gender                NVARCHAR(10)   NOT NULL,
    age                   TINYINT        NOT NULL,
    education_level       NVARCHAR(30)   NOT NULL,
    department            NVARCHAR(40)   NOT NULL,
    job_level             NVARCHAR(20)   NOT NULL,
    years_experience      TINYINT        NOT NULL,
    monthly_salary_egp    INT            NOT NULL,
    hire_date             DATE           NOT NULL,
    tenure_years          DECIMAL(4,1)   NOT NULL,
    work_mode             NVARCHAR(15)   NOT NULL,
    overtime_hours_month  DECIMAL(4,1)   NULL,
    job_satisfaction      DECIMAL(4,1)   NULL,
    performance_rating    DECIMAL(3,1)   NULL,
    job_satisfaction      TINYINT        NULL,
    left_company          NVARCHAR(3)    NOT NULL,
    company_name          NVARCHAR(100)  NOT NULL,
    industry              NVARCHAR(60)   NOT NULL,
    city                  NVARCHAR(60)   NOT NULL,
    founded_year          SMALLINT       NOT NULL,
    company_size          NVARCHAR(20)   NOT NULL,
    remote_policy         NVARCHAR(30)   NOT NULL,
    CONSTRAINT FK_employees_full_companies
        FOREIGN KEY (company_id) REFERENCES dbo.companies (company_id)
);
GO
