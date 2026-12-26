/* ============================================================
   HR Attrition Analytics - 03_load.sql
   Loads the three CSVs in data/ into the tables created by
   01_tables.sql. Replace the paths with the folder that holds them.
   The files are UTF-8 with a header row and LF line endings.
   ============================================================ */

USE HR_Analytics;
GO

/* Replace the three paths below with the folder that holds the CSVs.
   BULK INSERT takes a literal path, not a variable. */

/* Order matters: children first, then companies - it is the table the FK points at */
DELETE FROM dbo.employees_full;
DELETE FROM dbo.employees;
DELETE FROM dbo.companies;
GO

BULK INSERT dbo.companies
FROM 'C:\path\to\the\repo\data\companies.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a',
      CODEPAGE = '65001', TABLOCK);
GO

BULK INSERT dbo.employees
FROM 'C:\path\to\the\repo\data\employees.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a',
      CODEPAGE = '65001', TABLOCK);
GO

BULK INSERT dbo.employees_full
FROM 'C:\path\to\the\repo\data\employees_full.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a',
      CODEPAGE = '65001', TABLOCK);
GO

/* Verify: 60 / 3000 / 3000 */
SELECT 'companies' AS tbl, COUNT(*) AS rows_loaded FROM dbo.companies
UNION ALL SELECT 'employees', COUNT(*) FROM dbo.employees
UNION ALL SELECT 'employees_full', COUNT(*) FROM dbo.employees_full;
GO
