# Toman Bike Shop Financial & Ridership Analysis (T-SQL & Power BI)

Financial performance and ridership analysis for Toman Bike Shop across 2021–2022 (`34,758` hourly rider-type records), built with SQL Server (T-SQL) for data auditing, cleaning, and KPI modeling, and Power BI for reporting.

![Toman Bike Shop Power BI Dashboard](Dashboard.png)

## Repository Structure

```text
.
├── Dataset/
│   ├── bike_share_yr_0.csv            # 17,290 hourly records (2021)
│   ├── bike_share_yr_1.csv            # 17,468 hourly records (2022)
│   └── cost_table.csv                 # Annual unit price and COGS
├── Queries/
│   ├── 01_data_inspection.sql         # Schema, date parsing, duplicate key, and sensor checks
│   ├── 02_data_cleaning.sql           # Transactional DD/MM/YYYY -> DATE conversion (both years)
│   ├── 03_combined_financials.sql     # UNION ALL + cost_table join with revenue/COGS/profit
│   ├── 04_monthly_revenue_growth.sql  # Continuous 24-month MoM revenue growth & margins
│   └── 05_moving_average.sql          # Continuous 3-day trailing moving average of daily revenue
├── Dashboard.png                      # Power BI dashboard export
└── .gitattributes                     # Classifies SQL files as T-SQL on GitHub
```

## Summary KPIs (2021–2022)

| Metric | 2021 (`yr = 0`) | 2022 (`yr = 1`) | Combined Total | YoY Change |
|---|---:|---:|---:|---:|
| Unit Price | \$3.99 | \$4.99 | — | +25.1% |
| Unit COGS | \$1.24 | \$1.56 | — | +25.8% |
| Total Riders | 1,243,103 | 2,049,576 | 3,292,679 | +64.9% |
| Registered Riders | 995,851 | 1,676,811 | 2,672,662 | +68.4% |
| Casual Riders | 247,252 | 372,765 | 620,017 | +50.8% |
| Revenue | \$4,959,980.97 | \$10,227,384.24 | \$15,187,365.21 | +106.2% |
| Profit | \$3,418,533.25 | \$7,030,045.68 | \$10,448,578.93 | +105.6% |
| Net Profit Margin | 68.9% | 68.7% | 68.8% | -0.2 pp |

## Key Findings

### 1. Pricing and Demand Growth
Unit price rose **25.1%** (\$3.99 -> \$4.99) between 2021 and 2022 while ridership grew **64.9%** (`1.24M` -> `2.05M`), more than doubling revenue (+106.2%) and profit (+105.6%) while keeping net profit margin steady at **68.8%**.

Registered riders drove **81.2%** of total volume and grew faster (+68.4%) than casual riders (+50.8%). Because the year-over-year jump also reflects broader demand expansion rather than a controlled pricing experiment, the simple `%ΔQ / %ΔP` ratio (`+2.59`) should not be interpreted as causal price elasticity. Any further 10–15% price increase should be tested incrementally with separate tracking for casual vs. registered retention.

### 2. Seasonality and Revenue Peaks
- **Peak total revenue:** **June 2021** (\$572,613; 143,512 riders) and **September 2022** (\$1,090,679; 218,573 riders).
- **Largest month-over-month jumps:** **April 2021** (+48.1% MoM) and **March 2022** (+59.9% MoM) as ridership rebounded out of winter.
- **Seasonal totals:** Summer leads with **1,061,129 riders** (\$4.88M revenue), followed by Spring (`918,589`), Fall (`841,613`), and Winter (`471,348`).
- **Late-year decline:** Revenue fell every month from **October through December** in both years (dropping `-17.3%` and `-14.5%` in Nov–Dec 2021, and `-23.2%` and `-19.0%` in Nov–Dec 2022).

### 3. Weather Drivers
Across the 24 monthly aggregates, **average temperature** is the strongest driver of ridership (`r = +0.72`), followed by **average windspeed** (`r = -0.48`), while monthly average humidity shows little linear correlation (`r = +0.09`; hourly `r = -0.23`). Falling temperatures from September (`0.62` normalized) to December (`0.32`) account for most of the Q4 revenue contraction.

## Data Quality Notes (Raw CSV Audit)

Inspection of the raw CSVs (`Queries/01_data_inspection.sql`) surfaced four issues worth noting when interpreting daily or hourly metrics:

1. **Date format:** `dteday` is stored in British `DD/MM/YYYY` format (`1/1/2021`..`31/12/2022`), requiring SQL Server style `103` (`CONVERT(DATE, dteday, 103)`) rather than default US parsing.
2. **Leap-day key collision (`28/2/2022`):** `bike_share_yr_1.csv` contains **46 duplicate `(dteday, hr, rider_type)` keys (92 rows)** on `28/2/2022` (`weekday = 2` and `weekday = 3` both mapped to `28/2/2022` when the underlying 2012 leap-year dataset was shifted to 2022). This doubles recorded daily volume on Feb 28, 2022 and spikes the 3-day moving average across Feb 28–Mar 2, 2022.
3. **Humidity & windspeed zeros:** `10/3/2021` has **44 rows** with `hum = 0.00` (sensor outage), and **4,360 rows** (12.5%) record `windspeed = 0.00`.
4. **Missing hours:** Across 730 calendar days × 24 hours × 2 rider types (`35,040` expected rows), `282` hour-rider rows are absent (including a 23-hour gap on `29/10/2022`).

## Recommendations

- **Segmented pricing tests:** Test modest increases (10–15%) on registered passes or peak-summer casual fares while monitoring conversion separately, rather than assuming demand is price-insensitive.
- **Off-peak utilization (Q4–Q1):** Shift acquisition spend toward the Spring ramp (March–May) where momentum is strongest, and introduce commuter bundles or loyalty credits during October–December to soften winter drop-off.
- **Data pipeline guardrails:** Deduplicate or normalize the `28/2/2022` leap-day collision and filter `hum = 0` sensor readings before using hourly weather regressions.

## Requirements & Acknowledgement

- **SQL dialect:** SQL Server 2022+ (T-SQL; `04_monthly_revenue_growth.sql` uses `DATETRUNC`).
- **Acknowledgement:** Dataset and project prompt adapted from **AbsentData** on YouTube.
