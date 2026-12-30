/*Changing Data Types for Order Timestamps from text to DATETIME*/

UPDATE olist_analysis.orders
SET
    order_purchase_timestamp = NULLIF(order_purchase_timestamp, ''),
    order_approved_at = NULLIF(order_approved_at, ''),
    order_delivered_carrier_date = NULLIF(order_delivered_carrier_date, ''),
    order_delivered_customer_date = NULLIF(order_delivered_customer_date, ''),
    order_estimated_delivery_date = NULLIF(order_estimated_delivery_date, '');

ALTER TABLE olist_analysis.orders
    MODIFY COLUMN order_purchase_timestamp DATETIME NULL,
    MODIFY COLUMN order_approved_at DATETIME NULL,
    MODIFY COLUMN order_delivered_carrier_date DATETIME NULL,
    MODIFY COLUMN order_delivered_customer_date DATETIME NULL,
    MODIFY COLUMN order_estimated_delivery_date DATETIME NULL;

UPDATE olist_analysis.order_items
SET shipping_limit_date = NULL
WHERE shipping_limit_date IS NULL OR TRIM(shipping_limit_date) = '';

UPDATE olist_analysis.order_items
SET shipping_limit_date = NULL
WHERE shipping_limit_date IS NULL OR TRIM(shipping_limit_date) = '';

/*Making a cleaned table for the timestamps*/

CREATE TABLE IF NOT EXISTS olist_analysis.orders_clean AS
SELECT
    order_id,
    customer_id,
    order_status,
    CAST(NULLIF(order_purchase_timestamp, '') AS DATETIME) AS order_purchase_at,
    CAST(NULLIF(order_approved_at, '') AS DATETIME) AS order_approved_at,
    CAST(NULLIF(order_delivered_carrier_date, '') AS DATETIME) AS delivered_carrier_at,
    CAST(NULLIF(order_delivered_customer_date, '') AS DATETIME) AS delivered_customer_at,
    CAST(NULLIF(order_estimated_delivery_date, '') AS DATETIME) AS estimated_delivery_at
FROM olist_analysis.orders;