-- Database: retail_analytics.db

-- ==================================================
-- Part A: Customer Segmentation
-- ==================================================

-- Query 1: Customer-level K-Means features from the 13,500 enhanced orders.
-- Purpose: Prepare data for K-Means clustering
-- One row per customer who placed at least one enhanced order. No hidden profile labels.
WITH eligible AS (
    -- Join orders and order items to obtain transaction-level data.
    -- Replace missing discount values with zero.
    SELECT o.customer_id, o.order_id, oi.product_id,
           oi.quantity, oi.unit_price,
           COALESCE(oi.discount_pct, 0) AS discount_pct
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    -- Include enhanced, delivered orders only.
    WHERE o.order_priority IS NOT NULL
      AND o.order_status = 'Delivered'
), customer_features AS (
    -- Aggregate transaction data into customer-level features.
    SELECT customer_id,
           -- Number of unique orders per customer.
           COUNT(DISTINCT order_id) AS order_count,
           -- Total customer spending after discounts.
           ROUND(SUM(quantity * unit_price *
               (1 - discount_pct)), 2) AS total_spend,
           -- Total quantity of products purchased.
           SUM(quantity) AS units_purchased,
           -- Number of distinct products purchased.
           COUNT(DISTINCT product_id) AS product_diversity,
           -- Weighted average discount based on pre-discount value.
           -- NULLIF prevents division by zero.
           ROUND(
               SUM(quantity * unit_price * discount_pct) /
               NULLIF(SUM(quantity * unit_price), 0), 4
           ) AS avg_discount_weighted
    FROM eligible
    GROUP BY customer_id
)
-- Return one row per customer for K-Means analysis.
SELECT *
FROM customer_features
ORDER BY customer_id;


-- ==================================================
-- Part B: Late-Shipping Prediction
-- ==================================================

-- Query 2: Order-level late-shipping classification, enhanced orders only.
-- Purpose: Prepare predictors and target variable for Logistic Regression and Decision Tree
-- Use pre-shipment predictors only to prevent data leakage.
-- Actual shipment date is used only to construct the target.
-- Do not use invoice/payment data or hidden ml_customer_profiles.
WITH item_features AS (
    -- Aggregate order items to ensure one row per order.
    SELECT order_id,
           COUNT(*) AS item_lines,
           SUM(quantity) AS units,
           ROUND(SUM(quantity * unit_price *
               (1 - COALESCE(discount_pct, 0))), 2) AS order_value
    FROM order_items
    GROUP BY order_id
)
-- Join order information with aggregated item features.
SELECT o.order_id,
       o.order_date, 
       o.sales_channel,
       o.sales_region, 
       o.shipping_method,
       o.order_priority, 
       o.fulfillment_center,
       o.inventory_risk_flag, 
       o.warehouse_load_index,
       -- Extract weekday and month from order date.
       CAST(strftime('%w', o.order_date) AS INTEGER) AS order_weekday,
       CAST(strftime('%m', o.order_date) AS INTEGER) AS order_month,
       i.item_lines, i.units, i.order_value,
       -- Target: 1 = late shipment, 0 = on-time or early shipment.
       CASE WHEN date(o.actual_ship_date) > date(o.requested_ship_date)
            THEN 1 ELSE 0
       END AS late_shipping
FROM orders o
JOIN item_features i ON i.order_id = o.order_id
-- Filter enhanced, delivered orders with non-null shipment dates.
-- Order status is used for filtering, not prediction.
WHERE o.order_priority IS NOT NULL
  AND o.order_status = 'Delivered'
  AND o.actual_ship_date IS NOT NULL
  AND o.requested_ship_date IS NOT NULL
-- Sort chronologically for the 75/25 train-test split.
ORDER BY o.order_date, o.order_id;

