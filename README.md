# 💻 Online Electronics Store — Sales & Customer Analysis (Python, SQL, Excel & Power BI)

A multi-tool portfolio project analyzing two years (2023–2024) of order-level data for
an online electronics retailer — data cleaning and EDA in Python, KPI/window-function
queries in SQL, a live-formula Excel dashboard, and a Power BI dashboard.

## 📁 Repo Contents
| File / Folder | Description |
|---|---|
| [`data/electronics_store_orders.csv`](data/electronics_store_orders.csv) | Raw order line-item dataset (~4,400 rows) |
| [`data/electronics_store_orders_clean.csv`](data/electronics_store_orders_clean.csv) | Cleaned dataset (output of the Python script) |
| [`python/eda_electronics_sales.py`](python/eda_electronics_sales.py) | Data cleaning, EDA, and chart generation |
| [`sql/electronics_store_analysis.sql`](sql/electronics_store_analysis.sql) | KPI, cohort, and ranking queries |
| [`excel/Electronics_Store_Sales_Dashboard.xlsx`](excel/Electronics_Store_Sales_Dashboard.xlsx) | **Excel dashboard** — live formulas + charts |
| [`powerbi/PowerBI_Build_Guide.md`](powerbi/PowerBI_Build_Guide.md) | DAX measures + step-by-step Power BI build guide |

## 📊 Live Dashboard Links
- **Excel Dashboard:** [`excel/Electronics_Store_Sales_Dashboard.xlsx`](excel/Electronics_Store_Sales_Dashboard.xlsx)
- **Power BI Report:** `powerbi/Electronics_Store_Sales_Report.pbix` *(build using the guide above, then commit it here — see note below)* — once published to the Power BI Service, replace this line with your report's share link, e.g. `https://app.powerbi.com/view?r=<your-report-id>`

## Introduction
Data is the heartbeat of insight — this repo mirrors that idea by walking one dataset
through three tools: Python for cleaning/EDA, SQL for structured analysis, and
Excel + Power BI for stakeholder-facing dashboards.

**Dataset:** Synthetic 2023–2024 order data for ~830 customers across 5 product
categories (Laptops, Audio, Accessories, Monitors, Smart Home), 4 regions, and 3
customer segments (Consumer, Corporate, Small Business).

## Problem Statement
Identify the product categories, regions, and customer segments driving revenue and
profit, quantify the impact of discounting on margin, and flag high-value/repeat
customers worth prioritizing for retention — then present the findings in
dashboards two audiences (technical + business) can each use.

## Projects & Technologies Used
### 1. [Python](python/eda_electronics_sales.py)
Used for data cleaning, deduplication, KPI calculation, and chart generation with
`pandas`, `numpy`, and `matplotlib`.

### 2. [SQL](sql/electronics_store_analysis.sql)
Used to query the cleaned dataset: revenue/profit by category & region, top
customers by lifetime value, discount-vs-margin analysis, repeat vs. one-time
customer segmentation, and category-level product ranking via `RANK() OVER (...)`.

### 3. [Excel](excel/Electronics_Store_Sales_Dashboard.xlsx)
An interactive dashboard workbook — `Raw Data` sheet feeding a `Dashboard` sheet of
KPI cards, revenue-by-category and revenue-by-region tables, a monthly revenue/profit
trend table, all driven by live `SUMIF`/`SUMPRODUCT` formulas, plus a pie chart and
trend line chart.

### 4. Power BI
A four-page report (Executive Summary, Product Analysis, Customer Insights, Regional
Performance) — see [`powerbi/PowerBI_Build_Guide.md`](powerbi/PowerBI_Build_Guide.md)
for the DAX measures (including a repeat-customer-rate measure) and layout.

## Tech Stack
`Python` (pandas, numpy, matplotlib) · `SQL` (CTEs, window functions) ·
`Microsoft Excel` · `Power BI` (DAX)

## Getting Started
```bash
git clone <your-repo-url>
cd electronics-store-sales-analysis
pip install pandas numpy matplotlib
cd python && python eda_electronics_sales.py
```
1. Run `python/eda_electronics_sales.py` to regenerate the cleaned data, summary
   CSVs, and charts
2. Open `excel/Electronics_Store_Sales_Dashboard.xlsx` to explore the live dashboard
3. Run `sql/electronics_store_analysis.sql` against the cleaned CSV loaded into
   Postgres/MySQL
4. Follow `powerbi/PowerBI_Build_Guide.md` to build the Power BI report

## Contributing
Ideas for new analyses or dashboard improvements are welcome — open an issue or
submit a pull request.

## License
MIT — feel free to use this project as a template for your own portfolio.
