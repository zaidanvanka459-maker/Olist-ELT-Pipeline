CREATE TABLE olist_analysis.fct_orders AS
WITH item_totals AS (
    SELECT
        order_id,
        COUNT(*) AS item_count,
        SUM(price) AS total_item_price,
        SUM(freight_value) AS total_freight_value,
        SUM(price + freight_value) AS total_order_value
    FROM olist_analysis.order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment_value,
        MAX(payment_installments) AS max_installments
    FROM olist_analysis.order_payments
    GROUP BY order_id
)
SELECT
    o.order_id,
    o.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    COALESCE(i.item_count, 0) AS item_count,
    COALESCE(i.total_item_price, 0) AS total_item_price,
    COALESCE(i.total_freight_value, 0) AS total_freight_value,
    COALESCE(i.total_order_value, 0) AS total_order_value,
    COALESCE(p.total_payment_value, 0) AS total_payment_value,
    COALESCE(p.max_installments, 0) AS max_installments,
    DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) AS delivery_delay_days
FROM olist_analysis.orders o
LEFT JOIN olist_analysis.customers c
    ON o.customer_id = c.customer_id
LEFT JOIN item_totals i
    ON o.order_id = i.order_id
LEFT JOIN payment_totals p
    ON o.order_id = p.order_id;



SELECT COUNT(*) AS total_rows
FROM olist_analysis.fct_orders;

select * from olist_analysis.fct_orders limit 10;

-- Inspect Columns Types
DESCRIBE olist_analysis.fct_orders;

SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    item_count,
    total_order_value,
    total_payment_value,
    delivery_delay_days
FROM olist_analysis.fct_orders
WHERE total_order_value > 0
LIMIT 10;


--Checking the total sums of the numeric columns to ensure they match the expected values from the source tables

SELECT
    SUM(total_item_price) AS fct_item_price,
    SUM(total_freight_value) AS fct_freight,
    SUM(total_payment_value) AS fct_payments
FROM olist_analysis.fct_orders;


