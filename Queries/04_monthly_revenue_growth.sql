/*
===============================================================================
04 - Monthly Revenue & Month-over-Month Growth (SQL Server 2022+ / T-SQL)
===============================================================================
Calculates monthly ridership, revenue, profit, net profit margin, and
continuous month-over-month (MoM) revenue percentage change across all
24 months (2021-2022), without dropping January 2022 at the year boundary.
===============================================================================
*/

WITH combined_rides AS (
    SELECT dteday, yr, riders FROM bike_share_yr_0
    UNION ALL
    SELECT dteday, yr, riders FROM bike_share_yr_1
),
monthly_metrics AS (
    SELECT
        DATETRUNC(year, r.dteday)                               AS year_start,
        DATETRUNC(month, r.dteday)                              AS month_start,
        SUM(r.riders)                                           AS monthly_riders,
        CAST(SUM(r.riders * c.price) AS DECIMAL(14, 2))         AS monthly_revenue,
        CAST(SUM(r.riders * (c.price - c.COGS)) AS DECIMAL(14, 2)) AS monthly_profit
    FROM combined_rides AS r
    INNER JOIN cost_table AS c
        ON r.yr = c.yr
    GROUP BY
        DATETRUNC(year, r.dteday),
        DATETRUNC(month, r.dteday)
),
with_mom AS (
    SELECT
        YEAR(year_start)                                        AS calendar_year,
        month_start,
        monthly_riders,
        monthly_revenue,
        monthly_profit,
        CAST(
            monthly_profit / NULLIF(monthly_revenue, 0)
            AS DECIMAL(6, 4)
        )                                                       AS net_profit_margin,
        LAG(monthly_revenue, 1) OVER (
            ORDER BY month_start ASC
        )                                                       AS previous_month_revenue
    FROM monthly_metrics
)
SELECT
    calendar_year,
    month_start,
    monthly_riders,
    monthly_revenue,
    monthly_profit,
    net_profit_margin,
    previous_month_revenue,
    CAST(
        (monthly_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0)
        AS DECIMAL(8, 4)
    )                                                           AS mom_revenue_pct_change
FROM with_mom
ORDER BY month_start ASC;
