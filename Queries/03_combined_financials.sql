/*
===============================================================================
03 - Combined Dataset & Financial Metrics (SQL Server / T-SQL)
===============================================================================
Stacks bike_share_yr_0 (2021) and bike_share_yr_1 (2022) via UNION ALL,
joins annual pricing and COGS from cost_table, and calculates row-level
revenue, total COGS, and profit for Power BI reporting.
===============================================================================
*/

WITH combined_rides AS (
    SELECT
        dteday, season, yr, mnth, hr, holiday, weekday, workingday,
        weathersit, temp, atemp, hum, windspeed, rider_type, riders
    FROM bike_share_yr_0

    UNION ALL

    SELECT
        dteday, season, yr, mnth, hr, holiday, weekday, workingday,
        weathersit, temp, atemp, hum, windspeed, rider_type, riders
    FROM bike_share_yr_1
)
SELECT
    r.dteday,
    r.season,
    CASE r.season
        WHEN 1 THEN 'Winter'
        WHEN 2 THEN 'Spring'
        WHEN 3 THEN 'Summer'
        WHEN 4 THEN 'Fall'
    END                                                        AS season_name,
    r.yr,
    YEAR(r.dteday)                                             AS calendar_year,
    r.mnth,
    r.hr,
    r.holiday,
    r.weekday,
    r.workingday,
    r.weathersit,
    r.temp,
    r.atemp,
    r.hum,
    r.windspeed,
    r.rider_type,
    r.riders,
    c.price,
    c.COGS                                                     AS unit_cogs,
    CAST(r.riders * c.price AS DECIMAL(12, 2))                 AS revenue,
    CAST(r.riders * c.COGS AS DECIMAL(12, 2))                  AS total_cogs,
    CAST(r.riders * (c.price - c.COGS) AS DECIMAL(12, 2))      AS profit
FROM combined_rides AS r
INNER JOIN cost_table AS c
    ON r.yr = c.yr
ORDER BY r.dteday ASC, r.hr ASC, r.rider_type ASC;
