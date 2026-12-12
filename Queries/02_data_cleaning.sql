/*
===============================================================================
02 - Data Cleaning (SQL Server / T-SQL)
===============================================================================
Safely converts VARCHAR dteday (DD/MM/YYYY, style 103) to DATE on both
bike_share_yr_0 and bike_share_yr_1 in-place without losing columns or
duplicating rows.

Run after verifying 0 unparseable dates in 01_data_inspection.sql.
===============================================================================
*/

-- Clean bike_share_yr_0
BEGIN TRANSACTION;

ALTER TABLE bike_share_yr_0
ADD dteday_clean DATE;
GO

UPDATE bike_share_yr_0
SET dteday_clean = CONVERT(DATE, dteday, 103);

ALTER TABLE bike_share_yr_0
DROP COLUMN dteday;

EXEC sp_rename 'bike_share_yr_0.dteday_clean', 'dteday', 'COLUMN';

COMMIT TRANSACTION;
GO

-- Clean bike_share_yr_1
BEGIN TRANSACTION;

ALTER TABLE bike_share_yr_1
ADD dteday_clean DATE;
GO

UPDATE bike_share_yr_1
SET dteday_clean = CONVERT(DATE, dteday, 103);

ALTER TABLE bike_share_yr_1
DROP COLUMN dteday;

EXEC sp_rename 'bike_share_yr_1.dteday_clean', 'dteday', 'COLUMN';

COMMIT TRANSACTION;
GO

-- Post-cleaning verification: date ranges and row counts
SELECT
    'bike_share_yr_0' AS table_name,
    COUNT(*)          AS row_count,
    MIN(dteday)       AS min_date,
    MAX(dteday)       AS max_date
FROM bike_share_yr_0
UNION ALL
SELECT
    'bike_share_yr_1',
    COUNT(*),
    MIN(dteday),
    MAX(dteday)
FROM bike_share_yr_1;
