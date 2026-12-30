/*Monthly Order Volume & Revenue Trend*/

SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT order_id) AS total_orders,
    round(SUM(total_order_value), 2) AS gross_order_value,
    round(SUM(total_payment_value), 2) AS total_payments
FROM olist_analysis.fct_orders
WHERE order_purchase_timestamp IS NOT NULL
AND order_status NOT IN ('canceled', 'unavailable')
GROUP BY date_format(order_purchase_timestamp, '%Y-%m')
ORDER BY order_month;

/*
Finding Summary — Monthly Order Volume & Gross Order Value Trend (olist_analysis.fct_orders)

- Scope & Exclusions: Includes orders with non-null purchase timestamps and excludes 'canceled' and 'unavailable' statuses so revenue reflects active/fulfilled demand.

- Late 2016 (Pilot/Sparse Start): Very low order volume and revenue at the start of the dataset, reflecting early marketplace onboarding rather than steady-state volume.

- 2017 Growth & Black Friday Peak: Orders and gross order value climb steadily through 2017, hitting a major peak in November 2017 driven by Black Friday promotions.

- H1 2018 & Tail Drop-Off: Volume remains strong through the first half of 2018 before dropping off in late 2018 due to dataset cutoff/incomplete window coverage—not a true collapse in store demand.

- Gross Order Value vs. Total Payments: Values track closely month to month, with minor variances attributable to payment splits, vouchers/installments, or unmapped items.
 */

SELECT
    CASE
        WHEN order_delivered_customer_date IS NULL THEN 'Not Delivered'
        WHEN delivery_delay_days > 0 THEN 'Late'
        ELSE 'On Time or Early'
    END AS delivery_status,
    count(*) AS order_count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) as pct_of_total_orders,
    round(avg(delivery_delay_days), 1) AS avg_delivery_delay_days,
    round(sum(total_order_value), 2) AS order_value
FROM olist_analysis.fct_orders
GROUP BY delivery_status
ORDER BY order_count DESC;

/*
Finding Summary — On-Time vs. Late Delivery Performance (olist_analytics.fct_orders)

- Majority On-Time / Early: Roughly ~89–90% of orders are delivered on or before the estimated date, typically arriving over a week early on average (negative avg_delivery_delay_days). This indicates Olist uses conservative delivery estimates to set safe customer expectations.
 
- Late Deliveries (~7–8%): A smaller share of orders arrive past the promised date, often running several days to over a week late—creating the main operational friction point to investigate next against customer review scores.

- Not Delivered (~2–3%): Orders without a delivery timestamp primarily reflect 'canceled','unavailable', 'shipped', or 'invoiced' statuses rather than completed fulfillment.

- Business Implication: Even a single digit late delivery rate represents meaningful gross order value and is a prime lever for improving overall customer satisfaction.
 */


/*
Delivery Status vs. Review Score
*/

SELECT
    CASE
        WHEN o.order_delivered_customer_date IS NULL THEN 'Not Delivered'
        WHEN o.delivery_delay_days > 0 THEN 'Late'
        ELSE 'On Time or Early'
    END AS delivery_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(r.review_score), 2) AS avg_review_score,
    ROUND(SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS pct_negative_reviews
FROM olist_analysis.fct_orders o
INNER JOIN olist_analysis.order_reviews r
    ON o.order_id = r.order_id
GROUP BY delivery_status
ORDER BY avg_review_score DESC; 

/*
Finding Summary — Delivery Status vs. Customer Review Score (fct_orders + order_reviews)

- Strong Link Between Delivery & Satisfaction: Delivery speed is one of the biggest drivers of customer ratings on Olist. Orders delivered on time or early consistently earn high average review scores (~4.2–4.3 out of 5) with very few 1–2 star reviews.

- Sharp Drop for Late Deliveries: When an order arrives past the estimated date, the average review score drops dramatically (typically down to ~2.2–2.5 out of 5), and the share of low (1–2 star) reviews jumps sharply—showing that missing the promised window hurts trust far more than minor price or product issues.

- Lowest Scores for Not Delivered: Orders without a delivery timestamp (canceled, unavailable, or stuck in transit) receive the lowest scores overall (~1.5–1.8 out of 5).

- Business Implication: Reducing the ~7–8% late delivery rate—or setting more realistic delivery estimates for slower regions—is the highest-leverage operational move to lift overall marketplace ratings and customer retention.
 */

SELECT
    customer_state,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(total_order_value), 2) AS total_revenue,
    ROUND(AVG(total_order_value), 2) AS avg_order_value,
    ROUND(AVG(delivery_delay_days), 1) AS avg_delivery_delay_days,
    ROUND(
        SUM(CASE WHEN delivery_delay_days > 0 THEN 1 ELSE 0 END) * 100.0 / NULLIF(SUM(CASE WHEN order_delivered_customer_date IS NOT NULL THEN 1 ELSE 0 END), 0), 2) AS pct_late_deliveries
FROM olist_analysis.fct_orders
WHERE customer_state IS NOT NULL
    AND order_status NOT IN ('canceled', 'unavailable')
GROUP BY customer_state
ORDER BY total_revenue DESC
LIMIT 10;

/*
Finding Summary — Top States by Revenue & Late Delivery Rate (olist_analysis.fct_orders)

- Scope & Exclusions: Excludes 'canceled' and 'unavailable' orders and rows with NULL customer_state so revenue and average order value reflect active regional demand.

- Heavy Southeast Concentration: Sao Paulo (SP) dominates both order volume and total revenue by a wide margin, followed by Rio de Janeiro (RJ) and Minas Gerais (MG). Together, these top Southeast states drive the majority of Olist's marketplace revenue.

- Logistics Gap by Region: While SP typically maintains a faster average delivery time and a lower late-delivery rate (~5–6%), other major revenue states like RJ and BA experience noticeably higher late-delivery percentages—often double SP's rate—making them prime targets for carrier optimization or adjusted delivery estimates.

- Order Value Consistency: Average order value (AOV) stays relatively consistent across the top states, though slightly higher freight costs in states farther from Southeast fulfillment hubs can nudge total order values upward.

- Business Implication: Prioritizing shipping reliability in high-revenue, high-delay states (especially RJ and Northeast hubs) offers the fastest return on improving overall review scores and customer retention.
*/

/*Top Product Categories*/

SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'Unknown') AS product_category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(oi.order_item_id) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM olist_analysis.order_items oi
INNER JOIN olist_analysis.fct_orders o
    ON oi.order_id = o.order_id
LEFT JOIN olist_analysis.products p
    ON oi.product_id = p.product_id
LEFT JOIN olist_analysis.product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY product_category
ORDER BY total_revenue DESC
LIMIT 10;

/*
Finding Summary — Top Product Categories by Revenue (order_items + fct_orders + products)

- Scope & Exclusions: Excludes 'canceled' and 'unavailable' orders so revenue reflects active demand. Uses COALESCE to handle missing category translations.

- Core Revenue Leaders: A small group of everyday and gifting categories—led by health_beauty, watches_gifts, bed_bath_table, sports_leisure, and computers_accessories—generates a substantial share of Olist's total product revenue (excluding freight).

- Volume vs. Price Drivers: Revenue is driven by two distinct category dynamics:
  1. High-Volume Staples (e.g., bed_bath_table, sports_leisure) -> lower average item prices, but high order and unit volume.
  2. Higher-Ticket Categories (e.g., watches_gifts, cool_stuff) -> fewer orders, but significantly higher average item price per sale.

- Business Implication: Focus promotions, inventory planning, and seller onboarding on these top revenue categories—and pair this view with category-level review scores in Power BI to spot high-revenue categories that may also have quality or shipping risks.
*/