# 🛒 Walmart Weekly Sales Analysis: How Do Holidays and Stores Affect Sales?

![Excel](https://img.shields.io/badge/Excel-Cleaning%20%26%20Pivots-217346?logo=microsoftexcel&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-SQLite%20%7C%2024%20Queries-003B57?logo=sqlite&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Holiday%20Dashboard-F2C811?logo=powerbi&logoColor=black)
![Dataset](https://img.shields.io/badge/Data-Walmart%20Store%20Sales%20(Kaggle)-0071CE)

A combined **Excel + SQL + Power BI** project that answers one business question: **how much do holidays and individual stores change Walmart's weekly sales, and where should stock and staff go?** The same numbers are produced in every tool, so each stage can be checked against the others.

![Dashboard](powerbi/Walmart_Dashboard.png)

---

## 🎯 Business Question

Walmart sells every week, but a few weeks around holidays behave differently, and some stores are far bigger than others. This project finds:

- 🎄 Which holidays really lift sales, and by how much
- 🏬 How different the 45 stores are, and whether every store gains in holiday weeks
- 📅 Which months are strongest and weakest
- 🌡️ Whether weather, fuel price, CPI or unemployment explain sales

---

## 🔑 Key Findings

| # | Finding | Evidence |
|---|---|---|
| 1 | **Holiday weeks sell 7.8% more** | $1.12M against $1.04M average weekly sales per store |
| 2 | **Thanksgiving is the big one** | +41.3% ($1.47M per store-week); Super Bowl +3.6%, Labor Day +0.1% |
| 3 | **The flagged Christmas week is weak** | -7.7% ($0.96M). The data flags the week ending Dec 30/31, after the rush |
| 4 | **The real Christmas rush is hidden** | The weeks ending Dec 24, 2010 and Dec 23, 2011 are not flagged, yet they are the two biggest weeks ever: $80.9M and $77.0M in total, about $1.75M per store (+68.5%) |
| 5 | **Holidays are small in volume** | 10 holiday weeks out of 143 carry only 7.5% of all sales (Super Bowl 2.16%, Labor Day 2.09%, Thanksgiving 1.97%, Christmas 1.28%) |
| 6 | **Stores differ enormously** | Store 20 sells $301.4M, Store 33 only $37.2M: **8.1x** more. The top 12 stores make **45.1%** of all sales |
| 7 | **40 of 45 stores gain in holiday weeks** | The average store gains +7.4%, with a top of +19.4% (Store 7) |
| 8 | **Smaller stores gain least** | Uplift by size tier: +7.9%, +8.0%, +9.2% and **+4.9%** for the smallest quarter |
| 9 | **The effect repeats every year** | Thanksgiving +38.7% (2010) and +42.6% (2011); flagged Christmas -14.8% and -1.4% |
| 10 | **November and December lead** | December $1.28M and November $1.15M weekly average, against January $0.92M |
| 11 | **Sales are flat year to year** | Feb to Oct: $1.80B (2010), $1.79B (2011, -0.6%), $1.83B (2012, +2.5%) |
| 12 | **Outside factors explain little** | Correlation with weekly sales: temperature -0.064, fuel price +0.009, CPI -0.073, unemployment -0.106 |

**Recommendation:** stock and staff up for Thanksgiving and the week before Christmas, treat Super Bowl and Labor Day weeks like normal weeks, and plan the Christmas peak from the calendar (the week ending around Dec 23 or 24), not from the dataset's holiday flag.

---

## 🧰 Tools and Workflow

| Stage | Tool | What was done |
|---|---|---|
| 1️⃣ Clean and explore | **Microsoft Excel** | Excel Table `tblWalmart`, helper columns, five PivotTables, charts, a `Calc` sheet with `CORREL` |
| 2️⃣ Query | **SQL (SQLite, DB Browser)** | 24 queries with `GROUP BY`, `CASE WHEN`, a CTE, `NTILE`, `RANK`, `LAG`, a moving average and three views |
| 3️⃣ Visualise | **Power BI Desktop** | One-page holiday dashboard (see Stage 3) |

---

## 📦 Dataset

- **Source:** Walmart Store Sales on Kaggle (licence: see the dataset page on Kaggle)
- **File used:** `Walmart.csv`
- **Size:** 6,435 rows and 8 columns (45 stores x 143 weeks)
- **Period:** 5 Feb 2010 to 26 Oct 2012, one row per store per week

The raw file is not stored in this repository. Download it from Kaggle and place it in `data/`.

| Column | Meaning |
|---|---|
| `Store` | Store number, 1 to 45 |
| `Date` | Week ending date (text in `DD-MM-YYYY`) |
| `Weekly_Sales` | Sales of that store in that week, in dollars |
| `Holiday_Flag` | 1 if the week contains a holiday, otherwise 0 |
| `Temperature` | Average temperature in the region (°F) |
| `Fuel_Price` | Fuel cost in the region |
| `CPI` | Consumer price index |
| `Unemployment` | Unemployment rate |

---

## 🧹 Data Cleaning

| Check | Result |
|---|---|
| Rows | 6,435 |
| Missing values | 0 |
| Duplicate store-week rows | 0 |
| Stores without all 143 weeks | 0 |
| Zero or negative sales | 0 |
| Holiday weeks | 450 rows (10 weeks x 45 stores) |

Decisions:

- **Dates are text in `DD-MM-YYYY`.** They are converted to real dates in every tool (Excel, `SUBSTR` in SQL, a UK-locale type change in Power Query). A US-style read breaks every day above 12.
- **Holiday names are added.** The flag only says 0 or 1, so each holiday week is named from its month: February is Super Bowl, September is Labor Day, November is Thanksgiving, and December is Christmas.
- **The Christmas flag sits on the wrong week.** The dataset flags the week ending Dec 30/31. The real pre-Christmas peak (the weeks ending Dec 24, 2010 and Dec 23, 2011) is unflagged and counts as a "normal week" in flag-based numbers. This is kept as the dataset defines it and shown separately as the *Hidden Christmas Effect*.
- **Calendar years are not comparable.** 2010 starts in February and 2012 ends in October, so yearly totals and averages are biased by season. Years are compared only on **Feb to Oct**, which has exactly 39 weeks in each year.

---

## 📊 Stage 1: Excel

File: [`excel/Walmart_Sales.xlsx`](excel/Walmart_Sales.xlsx)

The data is an Excel Table named `tblWalmart` with helper columns for year, month and holiday name. Five PivotTables (`Pivot_Holiday`, `Pivot_Store`, `Pivot_Month`, `Pivot_Year`, `Pivot_Trend`) feed the charts. A `Calc` sheet holds the `CORREL` checks for temperature, fuel price, CPI and unemployment.

- Sales are shown in millions with the custom number format `$#,##0.0,,"M"` (thousands use `,"K"`).
- `Pivot_Trend` has a **Timeline slicer** and a date axis (major unit 3 months).
- `Pivot_Year` is filtered to **Feb to Oct** (months 2 to 10), so the three years are compared on the same weeks.
- The store chart shows **all 45 stores** sorted, not a Top 10 filter, so the lowest store (Store 33) stays visible.

---

## 🗄️ Stage 2: SQL

Files: [`sql/queries.sql`](sql/queries.sql) and the result screenshots in [`sql/images/`](sql/images/)

[`sql/queries.sql`](sql/queries.sql) contains all 24 queries. Result screenshots are included for the 8 key queries (5, 6, 7, 12, 15, 17, 21 and 23), which are linked in the table below.

Import [`Walmart.csv`](data/Walmart.csv) into DB Browser for SQLite as `walmart_raw`, then run the queries in order. **Query 1** builds the clean table `walmart` (real dates, year, month, holiday names). The checks in Queries 3 and 4 return 0, and Query 24 creates three views for Power BI.

| # | Query | What it answers |
|---|---|---|
| 1 | Clean table | Convert text dates, add holiday names |
| 2 | Check | Row count, stores, date range, total sales |
| 3 | Missing and invalid values | Any empty or non-positive values? |
| 4 | Duplicates and incomplete stores | Any duplicate store-weeks or missing weeks? |
| 5 | Overall KPIs | [Screenshot](sql/images/q05_overall_kpis.png) |
| 6 | Top 10 stores | [Screenshot](sql/images/q06_top10_stores.png) |
| 7 | Bottom 10 stores | [Screenshot](sql/images/q07_bottom10_stores.png) |
| 8 | Store rank and share of sales | Each store's share of company sales |
| 9 | Store segmentation | `NTILE(4)` performance tiers |
| 10 | Sales volatility by store | Standard deviation as % of the mean |
| 11 | Holiday vs normal weeks | Average sales per group |
| 12 | Holiday uplift % | [Screenshot](sql/images/q12_holiday_uplift.png) |
| 13 | Holiday uplift by store | Which stores gain most in holiday weeks? |
| 14 | Top 10 sales weeks | Shows the unflagged Dec 24 peaks |
| 15 | Yearly sales | [Screenshot](sql/images/q15_yearly_sales.png) |
| 16 | Like-for-like yearly comparison | Feb to Oct, 39 weeks each year |
| 17 | Monthly seasonality | [Screenshot](sql/images/q17_monthly_seasonality.png) |
| 18 | Weekly trend with 4-week moving average | Window function |
| 19 | Store growth, Jan to Oct 2012 vs 2011 | Fastest growing and declining stores |
| 20 | Sales by temperature band | Does weather matter? |
| 21 | Sales by unemployment band | [Screenshot](sql/images/q21_unemployment_bands.png) |
| 22 | Sales by fuel price band | Does fuel price matter? |
| 23 | Correlation of each factor with sales | [Screenshot](sql/images/q23_correlations.png) |
| 24 | Views for Power BI | `v_store_summary`, `v_monthly_sales`, `v_holiday_summary` |

```sql
WITH base AS (SELECT AVG(weekly_sales) AS normal_avg FROM walmart WHERE holiday_flag = 0)
SELECT holiday,
       ROUND(AVG(weekly_sales), 0) AS avg_sales,
       ROUND(100.0 * (AVG(weekly_sales) - normal_avg) / normal_avg, 2) AS uplift_pct
FROM walmart, base
WHERE holiday_flag = 1
GROUP BY holiday ORDER BY uplift_pct DESC;
```

### 🎄 Holiday uplift against a normal week

| Holiday | Average weekly sales per store | Uplift |
|---|---|---|
| Thanksgiving | $1,471,273 | +41.30% |
| Super Bowl | $1,079,128 | +3.64% |
| Labor Day | $1,042,427 | +0.11% |
| Christmas (flagged) | $960,833 | -7.72% |

Normal week average: $1,041,256.

### 🏬 Stores at the two ends

| | Store | Total sales |
|---|---|---|
| Top | 20 | $301.4M |
| Top | 4 | $299.5M |
| Top | 14 | $289.0M |
| Bottom | 33 | $37.2M |
| Bottom | 44 | $43.3M |
| Bottom | 5 | $45.5M |

---

## 📉 Stage 3: Power BI

Files: [`powerbi/Walmart_Sales.pbix`](powerbi/Walmart_Sales.pbix), [`powerbi/Walmart_Dashboard.pdf`](powerbi/Walmart_Dashboard.pdf) and [`powerbi/Walmart_Dashboard.png`](powerbi/Walmart_Dashboard.png) 

A one-page dashboard (1920 x 1080) built on `Walmart.csv` (6,435 rows). The `Date` column is converted with **Change Type, Using Locale, English (United Kingdom)** so that days above 12 load correctly.

- **5 KPI cards:** normal week average ($1.04M), holiday week average ($1.12M), overall holiday uplift (+7.8%), best holiday (Thanksgiving +41.3%) and stores with a holiday lift (40 / 45)
- **7 visuals:** weekly sales trend with holiday markers, holiday against normal week, holiday weight (donut), holiday uplift by store (ranked, with average line), uplift by store tier, a holiday-by-year matrix (*is the effect consistent?*) and the hidden Christmas effect
- **3 slicers:** year, store and holiday
- **Key Business Insight** strip with the answer in plain words
- Bars and matrix cells use gold for gains and pink or dark wine for losses, so the direction is visible at a glance

### 🧮 Calculated table and columns

```dax
Stores = ADDCOLUMNS ( VALUES ( Walmart[Store] ), "Store Sales", CALCULATE ( SUM ( Walmart[Weekly_Sales] ) ) )

Uplift Rank = RANKX ( ALL ( Stores ), [Holiday Uplift %], , DESC, DENSE )
```

`Stores[Store]` is related to `Walmart[Store]` (one to many). `Store Rank` and `Store Tier` (Q1 top 12, Q2 up to 23, Q3 up to 34, Q4 smallest) are calculated from `Store Sales`. `Holiday` and `Week Type` are sorted with their `Order` columns.

### 🧮 DAX measures

```dax
Total Sales = SUM ( Walmart[Weekly_Sales] )

Normal Avg =
CALCULATE (
    AVERAGE ( Walmart[Weekly_Sales] ),
    REMOVEFILTERS ( Walmart[Holiday] ),
    REMOVEFILTERS ( Walmart[Holiday Order] ),
    REMOVEFILTERS ( Walmart[Week Type] ),
    REMOVEFILTERS ( Walmart[Week Type Order] ),
    Walmart[Holiday_Flag] = 0
)

Holiday Avg = CALCULATE ( AVERAGE ( Walmart[Weekly_Sales] ), Walmart[Holiday_Flag] = 1 )

Holiday Uplift % = DIVIDE ( [Holiday Avg] - [Normal Avg], [Normal Avg] )

Holiday Weight =
DIVIDE (
    SUM ( Walmart[Weekly_Sales] ),
    CALCULATE (
        SUM ( Walmart[Weekly_Sales] ),
        REMOVEFILTERS ( Walmart[Holiday] ),
        REMOVEFILTERS ( Walmart[Holiday Order] ),
        REMOVEFILTERS ( Walmart[Week Type] ),
        REMOVEFILTERS ( Walmart[Week Type Order] )
    )
)

Stores With Lift = COUNTROWS ( FILTER ( Stores, [Holiday Uplift %] > 0 ) )

Stores Lift Label = [Stores With Lift] & " / " & COUNTROWS ( Stores )
```

A column that is sorted by another column also keeps the filter on its sort column, so every `REMOVEFILTERS` lists both the column and its `Order` column. Without that, `Holiday Weight` shows 100% on every row.

---

## 🗂️ Repository Structure

```
excel-sql-powerbi-walmart-weekly-sales-analysis/
├── README.md
├── excel/
│   └── Walmart_Sales.xlsx
├── sql/
│   ├── queries.sql
│   └── images/            (8 query result screenshots)
├── data/
       └── Walmart.csv              
└── powerbi/
    ├── Walmart_Sales.pbix
    ├── Walmart_Dashboard.pdf
    └── Walmart_Dashboard.png
```

## ▶️ How to Reproduce

1. Download `Walmart.csv` from the Kaggle dataset page and put it in `data/`.
2. **Excel:** Data, From Text/CSV; convert the dates; convert the range to a Table named `tblWalmart`; add the helper columns; build the five PivotTables.
3. **SQL:** in DB Browser for SQLite, import the CSV as `walmart_raw` (first line as column names), then run `sql/queries.sql` query by query. Query 1 creates the clean `walmart` table.
4. **Power BI:** open the `.pbix`, or load the CSV, set `Date` with the UK locale, add the table, columns and measures above, and set `powerbi/Walmart_Dashboard_Background.png` as the canvas background (1920 x 1080).

---

## ⚠️ Limitations

- The data covers 45 stores over about 2.7 years (Feb 2010 to Oct 2012), so there are only two Thanksgivings and two Christmases. The holiday effects are consistent but rest on few observations.
- `Holiday_Flag` marks the week ending Dec 30/31 as Christmas, not the week before it. Flag-based numbers therefore treat the real Christmas rush as a normal week.
- There is no cost, profit, product or customer data, so "best" means highest sales, not highest profit.
- Store numbers are anonymous, so the analysis cannot explain *why* a store is large or small.
- Correlations are weak and describe association only. Hot weeks (85°F and above) average $0.89M, but they fall in summer, so season and temperature cannot be separated here.
- Weekly sales are compared with each store's own normal weeks; no forecast is made.

---

## 👩‍💻 Author

**Imanathul Reyyan**
BSc Applied Data Analytics, University of Colombo

🔗 [LinkedIn](https://www.linkedin.com/in/imanathul-reyyan) · 🌐 [Portfolio](https://imanathulreyyan.github.io)

*Project 17 of 19 in my data analytics portfolio (Excel → SQL → Power BI → combined projects).*
