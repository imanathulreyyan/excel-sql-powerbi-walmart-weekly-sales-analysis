/* =====================================================================
   WALMART SALES ANALYSIS - SQL (SQLite)
   Project : Excel -> SQL -> Power BI
   Raw table   : walmart_raw
   Clean table : walmart
   ===================================================================== */


/* ---------------------------------------------------------------------
   Query 1: Clean table
   Purpose : Convert text date (dd-mm-yyyy) into proper date, year, month
             and add holiday names to create the analysis-ready table.
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS walmart;

CREATE TABLE walmart AS
SELECT
    Store AS store,
    DATE(SUBSTR(Date,7,4) || '-' || SUBSTR(Date,4,2) || '-' || SUBSTR(Date,1,2)) AS week_date,
    CAST(SUBSTR(Date,7,4) AS INTEGER) AS year,
    CAST(SUBSTR(Date,4,2) AS INTEGER) AS month,
    Weekly_Sales AS weekly_sales,
    Holiday_Flag AS holiday_flag,
    CASE WHEN Holiday_Flag = 0 THEN 'Normal week'
         WHEN SUBSTR(Date,4,2) = '02' THEN 'Super Bowl'
         WHEN SUBSTR(Date,4,2) = '09' THEN 'Labor Day'
         WHEN SUBSTR(Date,4,2) = '11' THEN 'Thanksgiving'
         ELSE 'Christmas' END AS holiday,
    Temperature AS temperature,
    Fuel_Price AS fuel_price,
    CPI AS cpi,
    Unemployment AS unemployment
FROM walmart_raw;


/* ---------------------------------------------------------------------
   Query 2: Check
   Purpose : Confirm the clean table loaded correctly (row count, stores,
             date range, total sales) and holiday labels look right.
   --------------------------------------------------------------------- */
SELECT COUNT(*) AS rows, COUNT(DISTINCT store) AS stores,
       MIN(week_date) AS first_week, MAX(week_date) AS last_week,
       ROUND(SUM(weekly_sales), 2) AS total_sales
FROM walmart;

SELECT holiday, COUNT(*) AS store_weeks, ROUND(AVG(weekly_sales)) AS avg_sales
FROM walmart GROUP BY holiday;


/* ---------------------------------------------------------------------
   Query 3: Missing and invalid values
   Purpose : Is any column empty, or any sales value zero / negative?
   --------------------------------------------------------------------- */
SELECT SUM(weekly_sales IS NULL) AS null_sales,
       SUM(temperature  IS NULL) AS null_temp,
       SUM(fuel_price   IS NULL) AS null_fuel,
       SUM(cpi          IS NULL) AS null_cpi,
       SUM(unemployment IS NULL) AS null_unemp,
       SUM(weekly_sales <= 0)    AS non_positive_sales
FROM walmart;


/* ---------------------------------------------------------------------
   Query 4: Duplicates and incomplete stores
   Purpose : Any duplicate store-week rows? Any store without all 143 weeks?
             (Both should be 0)
   --------------------------------------------------------------------- */
SELECT
  (SELECT COUNT(*) FROM (SELECT store, week_date FROM walmart
                         GROUP BY store, week_date HAVING COUNT(*) > 1)) AS duplicate_rows,
  (SELECT COUNT(*) FROM (SELECT store FROM walmart
                         GROUP BY store HAVING COUNT(*) <> 143))         AS incomplete_stores;


/* ---------------------------------------------------------------------
   Query 5: Overall KPIs
   Purpose : Headline numbers for the dashboard cards - total sales,
             average weekly sales, min and max week.
   --------------------------------------------------------------------- */
SELECT COUNT(DISTINCT store)        AS stores,
       COUNT(*)                     AS rows_cnt,
       ROUND(SUM(weekly_sales), 0)  AS total_sales,
       ROUND(AVG(weekly_sales), 0)  AS avg_weekly_sales,
       ROUND(MIN(weekly_sales), 0)  AS min_sales,
       ROUND(MAX(weekly_sales), 0)  AS max_sales
FROM walmart;

/* Insight: 45 stores, 6,435 store-weeks, total sales about $6.74B.
   Average weekly sales about $1.05M. Best week ($3.82M) is about 18x the weakest week ($0.21M). */


/* ---------------------------------------------------------------------
   Query 6: Top 10 stores by total sales
   Purpose : Which stores bring the most revenue?
   --------------------------------------------------------------------- */
SELECT store, ROUND(SUM(weekly_sales), 0) AS total_sales,
       ROUND(AVG(weekly_sales), 0) AS avg_weekly_sales
FROM walmart GROUP BY store ORDER BY total_sales DESC LIMIT 10;

/* Insight: Store 20 ($301.4M) and Store 4 ($299.5M) lead. Store 20's weekly average ($2.11M)
   is about 2x the company average. The top 10 stores (22% of stores) bring about 39% of total sales. */


/* ---------------------------------------------------------------------
   Query 7: Bottom 10 stores by total sales
   Purpose : Which stores are the weakest performers?
   --------------------------------------------------------------------- */
SELECT store, ROUND(SUM(weekly_sales), 0) AS total_sales,
       ROUND(AVG(weekly_sales), 0) AS avg_weekly_sales
FROM walmart GROUP BY store ORDER BY total_sales ASC LIMIT 10;

/* Insight: Stores 33 ($37.2M), 44 ($43.3M) and 5 ($45.5M) are the weakest.
   Store 20 sells about 8x more than Store 33, so there is a big gap between stores. */


/* ---------------------------------------------------------------------
   Query 8: Store rank and share of total sales
   Purpose : What % of company sales does each store contribute?
   --------------------------------------------------------------------- */
SELECT store,
       ROUND(SUM(weekly_sales), 0) AS total_sales,
       RANK() OVER (ORDER BY SUM(weekly_sales) DESC) AS sales_rank,
       ROUND(100.0 * SUM(weekly_sales) / (SELECT SUM(weekly_sales) FROM walmart), 2) AS pct_share
FROM walmart GROUP BY store ORDER BY sales_rank;


/* ---------------------------------------------------------------------
   Query 9: Store segmentation (quartiles)
   Purpose : Group the 45 stores into 4 performance tiers
             (1 = top 25% ... 4 = bottom 25%).
   --------------------------------------------------------------------- */
SELECT store, ROUND(SUM(weekly_sales), 0) AS total_sales,
       NTILE(4) OVER (ORDER BY SUM(weekly_sales) DESC) AS quartile
FROM walmart GROUP BY store ORDER BY total_sales DESC;


/* ---------------------------------------------------------------------
   Query 10: Sales volatility by store
   Purpose : Which stores have the most unstable weekly sales?
             (cv_pct = std dev as % of mean; higher = more unstable)
   --------------------------------------------------------------------- */
SELECT store,
       ROUND(AVG(weekly_sales), 0) AS mean_sales,
       ROUND(SQRT(AVG(weekly_sales*weekly_sales) - AVG(weekly_sales)*AVG(weekly_sales)), 0) AS std_dev,
       ROUND(100.0 * SQRT(AVG(weekly_sales*weekly_sales) - AVG(weekly_sales)*AVG(weekly_sales))
             / AVG(weekly_sales), 1) AS cv_pct
FROM walmart GROUP BY store ORDER BY cv_pct DESC;


/* ---------------------------------------------------------------------
   Query 11: Holiday vs normal weeks
   Purpose : Do holiday weeks sell more than normal weeks?
   --------------------------------------------------------------------- */
SELECT holiday, COUNT(*) AS store_weeks, ROUND(AVG(weekly_sales), 0) AS avg_sales
FROM walmart GROUP BY holiday ORDER BY avg_sales DESC;


/* ---------------------------------------------------------------------
   Query 12: Holiday uplift %
   Purpose : How much higher (or lower) is each holiday than a normal week?
   --------------------------------------------------------------------- */
WITH base AS (SELECT AVG(weekly_sales) AS normal_avg FROM walmart WHERE holiday_flag = 0)
SELECT holiday,
       ROUND(AVG(weekly_sales), 0) AS avg_sales,
       ROUND(100.0 * (AVG(weekly_sales) - normal_avg) / normal_avg, 2) AS uplift_pct
FROM walmart, base
WHERE holiday_flag = 1
GROUP BY holiday ORDER BY uplift_pct DESC;

/* Insight: Thanksgiving gives the biggest lift (+41.3%). Super Bowl +3.6%, Labor Day about 0%.
   Christmas shows -7.7% only because the dataset flags the Dec 30/31 week as Christmas;
   the real pre-Christmas rush (Dec 24 week) is unflagged and counted as a normal week. */


/* ---------------------------------------------------------------------
   Query 13: Holiday uplift by store
   Purpose : Which stores benefit most from holiday weeks?
   --------------------------------------------------------------------- */
SELECT store,
       ROUND(AVG(CASE WHEN holiday_flag = 1 THEN weekly_sales END), 0) AS holiday_avg,
       ROUND(AVG(CASE WHEN holiday_flag = 0 THEN weekly_sales END), 0) AS normal_avg,
       ROUND(100.0 * (AVG(CASE WHEN holiday_flag = 1 THEN weekly_sales END)
                    / AVG(CASE WHEN holiday_flag = 0 THEN weekly_sales END) - 1), 2) AS uplift_pct
FROM walmart GROUP BY store ORDER BY uplift_pct DESC;


/* ---------------------------------------------------------------------
   Query 14: Top 10 highest sales weeks
   Purpose : When did the biggest sales happen, and were they holidays?
   (Dec 24 weeks appear as 'Normal week' because the dataset flags
    Christmas only on the Dec 30/31 week.)
   --------------------------------------------------------------------- */
SELECT store, week_date, holiday, weekly_sales
FROM walmart ORDER BY weekly_sales DESC LIMIT 10;


/* ---------------------------------------------------------------------
   Query 15: Yearly sales
   Purpose : Total and average sales per year.
   (2010 = Feb-Dec, 2012 = Jan-Oct, so these are partial years.)
   --------------------------------------------------------------------- */
SELECT year, ROUND(SUM(weekly_sales), 0) AS total_sales,
       ROUND(AVG(weekly_sales), 0) AS avg_weekly_sales
FROM walmart GROUP BY year ORDER BY year;

/* Insight: 2010 = $2.29B, 2011 = $2.45B, 2012 = $2.00B. 2010 and 2012 are partial years
   (no Jan 2010; no Nov-Dec 2012), so totals are not directly comparable.
   The yearly averages ($1.060M, $1.046M, $1.034M) are not comparable either, because each year covers
   different months (Nov-Dec are the strongest, Jan the weakest). Use the Feb-Oct comparison in Query 16. */


/* ---------------------------------------------------------------------
   Query 16: Like-for-like yearly comparison (Feb-Oct)
   Purpose : Fair growth comparison, using only the months present in
             all 3 years.
   --------------------------------------------------------------------- */
SELECT year, ROUND(SUM(weekly_sales), 0) AS feb_oct_sales
FROM walmart WHERE month BETWEEN 2 AND 10
GROUP BY year ORDER BY year;

/* Insight: Every year has exactly 39 weeks in Feb-Oct, so this comparison is fair.
   2010 = $1.80B, 2011 = $1.79B (-0.6%), 2012 = $1.83B (+2.5%). Sales are essentially flat,
   with a small rise in 2012. */


/* ---------------------------------------------------------------------
   Query 17: Monthly seasonality
   Purpose : Which months are strongest and weakest on average?
   --------------------------------------------------------------------- */
SELECT month, ROUND(AVG(weekly_sales), 0) AS avg_weekly_sales
FROM walmart GROUP BY month ORDER BY month;

/* Insight: December is the peak ($1.28M weekly average), then November ($1.15M).
   January is the lowest ($0.92M); December is about 39% higher than January.
   Sep-Oct dip slightly (about $1.0M); other months are stable at $1.01M-$1.06M. */


/* ---------------------------------------------------------------------
   Query 18: Weekly trend with 4-week moving average
   Purpose : Smooth the weekly total sales to see the underlying trend.
   --------------------------------------------------------------------- */
WITH w AS (SELECT week_date, SUM(weekly_sales) AS s FROM walmart GROUP BY week_date)
SELECT week_date, ROUND(s, 0) AS total_sales,
       ROUND(AVG(s) OVER (ORDER BY week_date ROWS BETWEEN 3 PRECEDING AND CURRENT ROW), 0) AS ma_4wk
FROM w ORDER BY week_date;


/* ---------------------------------------------------------------------
   Query 19: Store growth (Jan-Oct 2012 vs Jan-Oct 2011)
   Purpose : Which stores are growing fastest, and which are declining?
   --------------------------------------------------------------------- */
SELECT store,
       ROUND(SUM(CASE WHEN year = 2011 AND month <= 10 THEN weekly_sales END), 0) AS sales_2011,
       ROUND(SUM(CASE WHEN year = 2012 THEN weekly_sales END), 0) AS sales_2012,
       ROUND(100.0 * (SUM(CASE WHEN year = 2012 THEN weekly_sales END)
                    / SUM(CASE WHEN year = 2011 AND month <= 10 THEN weekly_sales END) - 1), 2) AS growth_pct
FROM walmart GROUP BY store ORDER BY growth_pct DESC;


/* ---------------------------------------------------------------------
   Query 20: Sales by temperature band
   Purpose : Does weather affect sales?
   --------------------------------------------------------------------- */
SELECT CASE WHEN temperature < 32 THEN '1. Freezing (<32F)'
            WHEN temperature < 50 THEN '2. Cold (32-50F)'
            WHEN temperature < 70 THEN '3. Mild (50-70F)'
            WHEN temperature < 85 THEN '4. Warm (70-85F)'
            ELSE '5. Hot (85F+)' END AS temp_band,
       COUNT(*) AS n, ROUND(AVG(weekly_sales), 0) AS avg_sales
FROM walmart GROUP BY temp_band ORDER BY temp_band;


/* ---------------------------------------------------------------------
   Query 21: Sales by unemployment band
   Purpose : Do sales fall when unemployment is high?
   --------------------------------------------------------------------- */
SELECT CASE WHEN unemployment < 6  THEN '1. Low (<6)'
            WHEN unemployment < 8  THEN '2. Medium (6-8)'
            WHEN unemployment < 10 THEN '3. High (8-10)'
            ELSE '4. Very high (10+)' END AS unemp_band,
       COUNT(*) AS n, ROUND(AVG(weekly_sales), 0) AS avg_sales
FROM walmart GROUP BY unemp_band ORDER BY unemp_band;

/* Insight: When unemployment is 10+, average weekly sales are $842K, about 29% lower than
   the low-unemployment band ($1.18M). The 6-10 range is flat ($1.05M-$1.06M).
   Caution: this shows association, not cause (high-unemployment areas may simply have smaller stores). */


/* ---------------------------------------------------------------------
   Query 22: Sales by fuel price band
   Purpose : Do higher fuel prices reduce store sales?
   --------------------------------------------------------------------- */
SELECT CASE WHEN fuel_price < 3   THEN '1. Under $3'
            WHEN fuel_price < 3.5 THEN '2. $3 - 3.5'
            WHEN fuel_price < 4   THEN '3. $3.5 - 4'
            ELSE '4. $4+' END AS fuel_band,
       COUNT(*) AS n, ROUND(AVG(weekly_sales), 0) AS avg_sales
FROM walmart GROUP BY fuel_band ORDER BY fuel_band;


/* ---------------------------------------------------------------------
   Query 23: Correlation of each factor with weekly sales
   Purpose : Which factor (temperature, fuel, CPI, unemployment) is most
             related to sales? (-1 to +1; near 0 = weak relationship)
   --------------------------------------------------------------------- */
SELECT 'temperature' AS factor,
  ROUND((AVG(temperature*weekly_sales) - AVG(temperature)*AVG(weekly_sales)) /
   (SQRT(AVG(temperature*temperature) - AVG(temperature)*AVG(temperature)) *
    SQRT(AVG(weekly_sales*weekly_sales) - AVG(weekly_sales)*AVG(weekly_sales))), 3) AS corr
FROM walmart
UNION ALL
SELECT 'fuel_price',
  ROUND((AVG(fuel_price*weekly_sales) - AVG(fuel_price)*AVG(weekly_sales)) /
   (SQRT(AVG(fuel_price*fuel_price) - AVG(fuel_price)*AVG(fuel_price)) *
    SQRT(AVG(weekly_sales*weekly_sales) - AVG(weekly_sales)*AVG(weekly_sales))), 3)
FROM walmart
UNION ALL
SELECT 'cpi',
  ROUND((AVG(cpi*weekly_sales) - AVG(cpi)*AVG(weekly_sales)) /
   (SQRT(AVG(cpi*cpi) - AVG(cpi)*AVG(cpi)) *
    SQRT(AVG(weekly_sales*weekly_sales) - AVG(weekly_sales)*AVG(weekly_sales))), 3)
FROM walmart
UNION ALL
SELECT 'unemployment',
  ROUND((AVG(unemployment*weekly_sales) - AVG(unemployment)*AVG(weekly_sales)) /
   (SQRT(AVG(unemployment*unemployment) - AVG(unemployment)*AVG(unemployment)) *
    SQRT(AVG(weekly_sales*weekly_sales) - AVG(weekly_sales)*AVG(weekly_sales))), 3)
FROM walmart;

/* Insight: Unemployment -0.106, CPI -0.073, Temperature -0.064, Fuel price +0.009.
   All are very weak (within +/-0.11), so store size, holidays and season drive sales
   much more than these economic and weather factors. */


/* ---------------------------------------------------------------------
   Query 24: Views for Power BI
   Purpose : Ready-made summary tables to connect in Stage 3 (Power BI).
   --------------------------------------------------------------------- */
DROP VIEW IF EXISTS v_store_summary;
CREATE VIEW v_store_summary AS
SELECT store,
       SUM(weekly_sales) AS total_sales,
       AVG(weekly_sales) AS avg_sales,
       AVG(CASE WHEN holiday_flag = 1 THEN weekly_sales END) AS holiday_avg,
       AVG(CASE WHEN holiday_flag = 0 THEN weekly_sales END) AS normal_avg
FROM walmart GROUP BY store;

DROP VIEW IF EXISTS v_monthly_sales;
CREATE VIEW v_monthly_sales AS
SELECT year, month, SUM(weekly_sales) AS total_sales, AVG(weekly_sales) AS avg_sales
FROM walmart GROUP BY year, month;

DROP VIEW IF EXISTS v_holiday_summary;
CREATE VIEW v_holiday_summary AS
SELECT holiday, COUNT(*) AS store_weeks, AVG(weekly_sales) AS avg_sales
FROM walmart GROUP BY holiday;
