/*
===============================================================================
01 - Data Inspection & Quality Audit (SQL Server / T-SQL)
===============================================================================
Checks schema consistency, date parsing (DD/MM/YYYY -> style 103), missing
values, duplicate keys, and sensor anomalies across bike_share_yr_0,
bike_share_yr_1, and cost_table before cleaning or aggregation.
===============================================================================
*/

-- 1. Row counts per raw table
SELECT 'bike_share_yr_0' AS table_name, COUNT(*) AS row_count FROM bike_share_yr_0
UNION ALL
SELECT 'bike_share_yr_1', COUNT(*) FROM bike_share_yr_1
UNION ALL
SELECT 'cost_table', COUNT(*) FROM cost_table;

-- 2. Verify dteday parsing under British format (DD/MM/YYYY, style 103)
--    Expected: 0 unparseable rows for both tables
SELECT 'bike_share_yr_0' AS table_name, dteday
FROM bike_share_yr_0
WHERE TRY_CONVERT(DATE, dteday, 103) IS NULL
UNION ALL
SELECT 'bike_share_yr_1', dteday
FROM bike_share_yr_1
WHERE TRY_CONVERT(DATE, dteday, 103) IS NULL;

-- 3. Check for NULLs or negative ridership values
WITH combined_raw AS (
    SELECT * FROM bike_share_yr_0
    UNION ALL
    SELECT * FROM bike_share_yr_1
)
SELECT
    SUM(CASE WHEN dteday IS NULL THEN 1 ELSE 0 END)     AS null_dteday,
    SUM(CASE WHEN yr IS NULL THEN 1 ELSE 0 END)         AS null_yr,
    SUM(CASE WHEN rider_type IS NULL THEN 1 ELSE 0 END) AS null_rider_type,
    SUM(CASE WHEN riders IS NULL THEN 1 ELSE 0 END)     AS null_riders,
    SUM(CASE WHEN riders < 0 THEN 1 ELSE 0 END)         AS negative_riders,
    SUM(CASE WHEN riders = 0 THEN 1 ELSE 0 END)         AS zero_riders
FROM combined_raw;

-- 4. Primary-key uniqueness check: (dteday, hr, rider_type)
--    Known raw data anomaly: 46 duplicate keys (92 rows) on 28/2/2022 caused by
--    shifting 2012 leap-day records (29 Feb) onto 28 Feb 2022 (weekday 2 and 3).
WITH combined_raw AS (
    SELECT * FROM bike_share_yr_0
    UNION ALL
    SELECT * FROM bike_share_yr_1
)
SELECT
    dteday,
    hr,
    rider_type,
    COUNT(*) AS duplicate_count
FROM combined_raw
GROUP BY dteday, hr, rider_type
HAVING COUNT(*) > 1
ORDER BY dteday, hr, rider_type;

-- 5. Environmental sensor anomaly check (zero humidity / zero windspeed)
--    Known raw data anomalies: 44 rows with hum = 0 on 10/3/2021; 4,360 rows with windspeed = 0.
WITH combined_raw AS (
    SELECT * FROM bike_share_yr_0
    UNION ALL
    SELECT * FROM bike_share_yr_1
)
SELECT
    SUM(CASE WHEN hum = 0 THEN 1 ELSE 0 END)       AS zero_humidity_rows,
    SUM(CASE WHEN windspeed = 0 THEN 1 ELSE 0 END) AS zero_windspeed_rows
FROM combined_raw;
