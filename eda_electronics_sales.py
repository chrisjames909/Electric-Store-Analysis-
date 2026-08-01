"""
Online Electronics Store - Exploratory Data Analysis
------------------------------------------------------
Cleans the raw orders export and produces the summary tables/charts
used in the Power BI dashboard and the write-up in README.md.

Libraries: pandas, numpy, matplotlib
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

# ---------------------------------------------------------------
# 1. Load & clean
# ---------------------------------------------------------------
df = pd.read_csv("../data/electronics_store_orders.csv", parse_dates=["order_date"])

df.drop_duplicates(inplace=True)
df = df[df["quantity"] > 0]                     # drop bad rows
df["discount"] = df["discount"].fillna(0)
df["order_month"] = df["order_date"].dt.to_period("M").astype(str)
df["margin_pct"] = (df["profit"] / df["total_sales"]).round(3)

print(f"Rows after cleaning: {len(df):,}")
print(df.dtypes)

# ---------------------------------------------------------------
# 2. Headline KPIs
# ---------------------------------------------------------------
kpis = {
    "total_revenue": round(df["total_sales"].sum(), 2),
    "total_profit": round(df["profit"].sum(), 2),
    "profit_margin_pct": round(df["profit"].sum() / df["total_sales"].sum() * 100, 1),
    "total_orders": df["order_id"].nunique(),
    "total_customers": df["customer_id"].nunique(),
    "avg_order_value": round(df["total_sales"].sum() / df["order_id"].nunique(), 2),
}
print("\nKPIs:", kpis)

# ---------------------------------------------------------------
# 3. Revenue by category
# ---------------------------------------------------------------
by_category = (
    df.groupby("product_category")
    .agg(revenue=("total_sales", "sum"), profit=("profit", "sum"))
    .assign(margin_pct=lambda x: (x["profit"] / x["revenue"] * 100).round(1))
    .sort_values("revenue", ascending=False)
)
print("\nRevenue by category:\n", by_category)

# ---------------------------------------------------------------
# 4. Monthly trend
# ---------------------------------------------------------------
monthly = df.groupby("order_month").agg(revenue=("total_sales", "sum"),
                                         profit=("profit", "sum")).reset_index()

# ---------------------------------------------------------------
# 5. Top customers
# ---------------------------------------------------------------
top_customers = (
    df.groupby(["customer_id", "customer_segment", "region"])
    .agg(orders=("order_id", "nunique"), lifetime_value=("total_sales", "sum"))
    .sort_values("lifetime_value", ascending=False)
    .head(10)
)

# ---------------------------------------------------------------
# 6. Charts (saved for the README / dashboard prep)
# ---------------------------------------------------------------
fig, ax = plt.subplots(figsize=(9, 5))
ax.plot(monthly["order_month"], monthly["revenue"], marker="o", label="Revenue")
ax.plot(monthly["order_month"], monthly["profit"], marker="o", label="Profit")
ax.set_title("Monthly Revenue & Profit Trend")
ax.set_xlabel("Month")
ax.set_ylabel("USD")
ax.legend()
plt.xticks(rotation=45)
plt.tight_layout()
plt.savefig("../charts/monthly_trend.png", dpi=150)

fig2, ax2 = plt.subplots(figsize=(7, 5))
by_category["revenue"].sort_values().plot(kind="barh", ax=ax2, color="#2E86AB")
ax2.set_title("Revenue by Product Category")
ax2.set_xlabel("Revenue (USD)")
plt.tight_layout()
plt.savefig("../charts/revenue_by_category.png", dpi=150)

# ---------------------------------------------------------------
# 7. Export clean/summary tables for the Excel workbook & Power BI
# ---------------------------------------------------------------
df.to_csv("../data/electronics_store_orders_clean.csv", index=False)
by_category.to_csv("../data/summary_by_category.csv")
monthly.to_csv("../data/summary_monthly.csv", index=False)
top_customers.to_csv("../data/summary_top_customers.csv")

print("\nDone. Clean data + summary CSVs + charts written to ../data/")
