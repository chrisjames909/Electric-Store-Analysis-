/* ============================================================
   ONLINE ELECTRONICS STORE - SALES & CUSTOMER ANALYSIS
   Dataset: electronics_store_orders.csv (loaded into table orders)
   Engine: written for PostgreSQL / MySQL (notes for SQL Server inline)
   ============================================================ */

-- 0. Table definition
CREATE TABLE orders (
    order_id          VARCHAR(10),
    order_date        DATE,
    customer_id       VARCHAR(10),
    customer_segment  VARCHAR(20),
    region            VARCHAR(30),
    product_category  VARCHAR(30),
    product_name      VARCHAR(60),
    quantity          INT,
    unit_price        DECIMAL(8,2),
    discount          DECIMAL(4,2),
    total_sales       DECIMAL(10,2),
    profit            DECIMAL(10,2),
    ship_mode         VARCHAR(20)
);

-- 1. Headline KPIs
SELECT
    ROUND(SUM(total_sales), 2)               AS total_revenue,
    ROUND(SUM(profit), 2)                    AS total_profit,
    ROUND(100.0 * SUM(profit) / SUM(total_sales), 1) AS profit_margin_pct,
    COUNT(DISTINCT order_id)                 AS total_orders,
    COUNT(DISTINCT customer_id)              AS total_customers,
    ROUND(SUM(total_sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM orders;

-- 2. Revenue & Profit by Product Category
SELECT
    product_category,
    ROUND(SUM(total_sales), 2) AS revenue,
    ROUND(SUM(profit), 2)      AS profit,
    ROUND(100.0 * SUM(profit) / SUM(total_sales), 1) AS margin_pct
FROM orders
GROUP BY product_category
ORDER BY revenue DESC;

-- 3. Top 10 Products by Revenue
SELECT
    product_name,
    SUM(quantity)               AS units_sold,
    ROUND(SUM(total_sales), 2)  AS revenue
FROM orders
GROUP BY product_name
ORDER BY revenue DESC
LIMIT 10;

-- 4. Sales & Profit by Region
SELECT
    region,
    ROUND(SUM(total_sales), 2) AS revenue,
    ROUND(SUM(profit), 2)      AS profit,
    COUNT(DISTINCT order_id)   AS orders
FROM orders
GROUP BY region
ORDER BY revenue DESC;

-- 5. Customer Segment Performance
SELECT
    customer_segment,
    COUNT(DISTINCT customer_id)  AS customers,
    ROUND(SUM(total_sales), 2)   AS revenue,
    ROUND(SUM(total_sales) / COUNT(DISTINCT customer_id), 2) AS revenue_per_customer
FROM orders
GROUP BY customer_segment
ORDER BY revenue DESC;

-- 6. Monthly Revenue Trend
SELECT
    DATE_TRUNC('month', order_date) AS sales_month,   -- SQL Server: DATEFROMPARTS(YEAR(order_date),MONTH(order_date),1)
    ROUND(SUM(total_sales), 2)      AS revenue,
    ROUND(SUM(profit), 2)           AS profit
FROM orders
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY sales_month;

-- 7. Top 10 Customers by Lifetime Value
SELECT
    customer_id,
    customer_segment,
    region,
    COUNT(DISTINCT order_id)   AS orders_placed,
    ROUND(SUM(total_sales), 2) AS lifetime_value
FROM orders
GROUP BY customer_id, customer_segment, region
ORDER BY lifetime_value DESC
LIMIT 10;

-- 8. Discount Impact on Profit Margin
SELECT
    discount,
    COUNT(*)                    AS line_items,
    ROUND(AVG(total_sales), 2)  AS avg_sale,
    ROUND(SUM(profit) / SUM(total_sales) * 100, 1) AS margin_pct
FROM orders
GROUP BY discount
ORDER BY discount;

-- 9. Shipping Mode Preference by Segment
SELECT
    customer_segment,
    ship_mode,
    COUNT(*) AS line_items,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY customer_segment), 1) AS pct_within_segment
FROM orders
GROUP BY customer_segment, ship_mode
ORDER BY customer_segment, pct_within_segment DESC;

-- 10. Repeat vs One-Time Customers
WITH order_counts AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS n_orders, SUM(total_sales) AS ltv
    FROM orders
    GROUP BY customer_id
)
SELECT
    CASE WHEN n_orders > 1 THEN 'Repeat Customer' ELSE 'One-Time Customer' END AS customer_type,
    COUNT(*)                       AS customers,
    ROUND(AVG(ltv), 2)             AS avg_lifetime_value,
    ROUND(SUM(ltv), 2)             AS total_revenue
FROM order_counts
GROUP BY CASE WHEN n_orders > 1 THEN 'Repeat Customer' ELSE 'One-Time Customer' END;

-- 11. Rank Products Within Each Category by Revenue (window function)
SELECT *
FROM (
    SELECT
        product_category,
        product_name,
        ROUND(SUM(total_sales), 2) AS revenue,
        RANK() OVER (PARTITION BY product_category ORDER BY SUM(total_sales) DESC) AS rank_in_category
    FROM orders
    GROUP BY product_category, product_name
) ranked
WHERE rank_in_category <= 3
ORDER BY product_category, rank_in_category;
