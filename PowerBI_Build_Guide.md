# Power BI Dashboard — Build Guide (Electronics Store Sales & Customers)

> **Note:** A `.pbix` file is a binary format produced by Power BI Desktop, which isn't
> available in this environment, so it can't be generated directly here. This guide
> plus the DAX measures below let you build the exact same dashboard in Power BI
> Desktop in about 10-15 minutes, then commit the resulting `.pbix` to this repo.

## 1. Get the data in
1. Open Power BI Desktop → **Get Data** → **Text/CSV**
2. Load `data/electronics_store_orders_clean.csv` (the cleaned output of
   `python/eda_electronics_sales.py`)
3. In Power Query, set data types: `order_date` → Date, `unit_price`/`total_sales`/
   `profit` → Decimal Number, `discount` → Percentage, `quantity` → Whole Number
4. Close & Apply

## 2. Create a Date table
```dax
DateTable = CALENDAR(MIN(orders[order_date]), MAX(orders[order_date]))
```
Mark as Date table, relate `DateTable[Date]` → `orders[order_date]`.

## 3. DAX Measures
```dax
Total Revenue = SUM(orders[total_sales])

Total Profit = SUM(orders[profit])

Profit Margin % = DIVIDE([Total Profit], [Total Revenue])

Total Orders = DISTINCTCOUNT(orders[order_id])

Total Customers = DISTINCTCOUNT(orders[customer_id])

Average Order Value = DIVIDE([Total Revenue], [Total Orders])

Revenue per Customer = DIVIDE([Total Revenue], [Total Customers])

Revenue YoY % = 
VAR CurrYear = [Total Revenue]
VAR PrevYear = CALCULATE([Total Revenue], SAMEPERIODLASTYEAR(DateTable[Date]))
RETURN DIVIDE(CurrYear - PrevYear, PrevYear)

Repeat Customer Rate = 
VAR CustomersWithMultipleOrders =
    CALCULATE(
        DISTINCTCOUNT(orders[customer_id]),
        FILTER(
            VALUES(orders[customer_id]),
            CALCULATE(DISTINCTCOUNT(orders[order_id])) > 1
        )
    )
RETURN DIVIDE(CustomersWithMultipleOrders, [Total Customers])
```

## 4. Pages to build
- **Executive Summary**: KPI cards (Revenue, Profit, Margin %, Orders, Customers, AOV)
  + monthly Revenue/Profit trend line + Region slicer
- **Product Analysis**: Revenue & Profit by `product_category` (bar), top 10 products
  by revenue (table), discount vs. margin scatter
- **Customer Insights**: top 10 customers by lifetime value, segment performance
  (Consumer / Corporate / Small Business), repeat vs. one-time customer split
- **Regional Performance**: filled map or bar chart of Revenue/Profit by `region`,
  shipping mode mix by segment

## 5. Publish & link back
Once built, save as `powerbi/Electronics_Store_Sales_Report.pbix` in this folder,
commit it, and it will be reachable from the repo at:

`powerbi/Electronics_Store_Sales_Report.pbix`

If you publish it to the Power BI Service, add the sharable report link in `README.md`
under **Live Dashboard Links**.
