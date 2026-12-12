/*
===============================================================================
05 - Daily Revenue & 3-Day Moving Average (SQL Server / T-SQL)
===============================================================================
Aggregates hourly records to daily totals and computes a continuous 3-day
trailing moving average across the 2021-2022 timeline (no artificial reset
on January 1, 2022).
===============================================================================
*/

WITH combined_rides AS (
    SELECT dteday, yr, riders FROM bike_share_yr_0
    UNION ALL
    SELECT dteday, yr, riders FROM bike_share_yr_1
),
daily_revenue AS (
    SELECT
        YEAR(r.dteday)                                          AS calendar_year,
        r.dteday,
        SUM(r.riders)                                           AS daily_riders,
        CAST(SUM(r.riders * c.price) AS DECIMAL(12, 2))         AS revenue_per_day
    FROM combined_rides AS r
    INNER JOIN cost_table AS c
        ON r.yr = c.yr
    GROUP BY
        YEAR(r.dteday),
        r.dteday
)
SELECT
    calendar_year,
    dteday,
    daily_riders,
    revenue_per_day,
    CAST(
        ROUND(
            AVG(revenue_per_day) OVER (
                ORDER BY dteday ASC
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            ),
            2
        ) AS DECIMAL(12, 2)
    )                                                           AS three_day_ma_revenue
FROM daily_revenue
ORDER BY dteday ASC;
