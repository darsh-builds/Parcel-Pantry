-- gold_orders
CREATE OR REFRESH MATERIALIZED VIEW gold_orders
COMMENT 'Single-row summary for all orders: order count, order values, tips, cancellation rate, and per-order unit and line-item statistics.'
AS
WITH order_items_frequency AS (
    SELECT
        order_id,
        SUM(quantity) AS units_per_order,
        COUNT(*) AS line_items_per_order
    FROM silver_order_items
    GROUP BY order_id
)

SELECT
    COUNT(*) AS total_orders,
    CAST(
        100.0 *
        COUNT(
            CASE
                WHEN o.order_status = 'cancelled'
                    THEN 1
            END
        ) / NULLIF(COUNT(*), 0)
        AS DECIMAL(10, 2)
    ) AS cancellation_rate,
    CAST(
        COALESCE(SUM(o.tip), 0)
        AS DECIMAL(18, 2)
    ) AS total_tips,
    CAST(AVG(o.tip) AS DECIMAL(18, 2)) AS avg_tip_value,
    CAST(
        COALESCE(SUM(o.total_amount), 0)
        AS DECIMAL(18, 2)
    ) AS total_order_value,
    CAST(
        COALESCE(
            SUM(
                CASE
                    WHEN o.order_status = 'delivered'
                        THEN o.total_amount
                END
            ), 0
        ) AS DECIMAL(18, 2)
    ) AS delivered_order_value,
    CAST(AVG(o.total_amount) AS DECIMAL(18, 2)) AS avg_order_value,
    CAST(MIN(o.total_amount) AS DECIMAL(18, 2)) AS min_order_value,
    CAST(MAX(o.total_amount) AS DECIMAL(18, 2)) AS max_order_value,
    CAST(AVG(i.units_per_order) AS DECIMAL(10, 2)) AS avg_units_per_order,
    MIN(i.units_per_order) AS min_units_per_order,
    MAX(i.units_per_order) AS max_units_per_order,
    CAST(AVG(i.line_items_per_order) AS DECIMAL(10, 2)) AS avg_line_items_per_order,
    MIN(i.line_items_per_order) AS min_line_items_per_order,
    MAX(i.line_items_per_order) AS max_line_items_per_order
FROM silver_orders o
LEFT JOIN order_items_frequency i
    USING (order_id);


-- gold_orders_by_payment_method
CREATE OR REFRESH MATERIALIZED VIEW gold_orders_by_payment_method
COMMENT 'Order and monetary metrics grouped by payment method.'
AS
SELECT
    payment_method,
    COUNT(*) AS total_orders,
    CAST(
        100.0 *
        COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER(), 0)
        AS DECIMAL(10, 2)
    ) AS pct_of_total_orders,
    CAST(AVG(tip) AS DECIMAL(10, 2)) AS avg_tip_value,
    CAST(
        COALESCE(SUM(tip), 0)
        AS DECIMAL(18, 2)
    ) AS total_tips,
    CAST(
        COALESCE(SUM(total_amount), 0)
        AS DECIMAL(18, 2)
    ) AS total_order_value,
    CAST(
        COALESCE(
            SUM(
                CASE
                    WHEN order_status = 'delivered'
                        THEN total_amount
                END
            ), 0
        ) AS DECIMAL(18, 2)
    ) AS delivered_order_value,
    CAST(AVG(total_amount) AS DECIMAL(10, 2)) AS avg_cart_value,
    CAST(MIN(total_amount) AS DECIMAL(18, 2)) AS min_cart_value,
    CAST(MAX(total_amount) AS DECIMAL(18, 2)) AS max_cart_value
FROM silver_orders
GROUP BY payment_method;

-- gold_orders_by_order_status
CREATE OR REFRESH MATERIALIZED VIEW gold_orders_by_order_status
COMMENT 'Order and monetary metrics by order status, including each status share of all orders.'
AS
SELECT
    order_status,
    COUNT(*) AS total_orders,
    CAST(
        100.0 *
        COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER(), 0)
        AS DECIMAL(10, 2)
    ) AS pct_of_total_orders,
    CAST(
        COALESCE(SUM(tip), 0)
        AS DECIMAL(18, 2)
    ) AS total_tips,
    CAST(AVG(tip) AS DECIMAL(18, 2)) AS avg_tip_value,
    CAST(
        COALESCE(SUM(total_amount), 0)
        AS DECIMAL(18, 2)
    ) AS total_order_value,
    CAST(AVG(total_amount) AS DECIMAL(18, 2)) AS avg_cart_value,
    CAST(MIN(total_amount) AS DECIMAL(18, 2)) AS min_cart_value,
    CAST(MAX(total_amount) AS DECIMAL(18, 2)) AS max_cart_value
FROM silver_orders
GROUP BY order_status;

-- gold_monthly_orders
CREATE OR REFRESH MATERIALIZED VIEW gold_monthly_orders
COMMENT 'Order and monetary metrics grouped by calendar year and month.'
AS
SELECT
    EXTRACT(YEAR FROM order_ts) AS year,
    EXTRACT(MONTH FROM order_ts) AS month,
    COUNT(*) AS total_orders,
    CAST(
        100.0 *
        COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER(), 0)
        AS DECIMAL(10, 2)
    ) AS pct_of_total_orders,
    CAST(
        COALESCE(SUM(tip), 0)
        AS DECIMAL(18, 2)
    ) AS total_tips,
    CAST(AVG(tip) AS DECIMAL(18, 2)) AS avg_tip_value,
    CAST(
        COALESCE(SUM(total_amount), 0)
        AS DECIMAL(18, 2)
    ) AS total_order_value,
    CAST(
        COALESCE(
            SUM(
                CASE
                    WHEN order_status = 'delivered'
                        THEN total_amount
                END
            ), 0
        ) AS DECIMAL(18, 2)
    ) AS delivered_order_value,
    CAST(AVG(total_amount) AS DECIMAL(18, 2)) AS avg_cart_value,
    CAST(MIN(total_amount) AS DECIMAL(18, 2)) AS min_cart_value,
    CAST(MAX(total_amount) AS DECIMAL(18, 2)) AS max_cart_value
FROM silver_orders
GROUP BY
    EXTRACT(YEAR FROM order_ts),
    EXTRACT(MONTH FROM order_ts);

-- gold_orders_by_payment_method_and_status
CREATE OR REFRESH MATERIALIZED VIEW gold_orders_by_payment_method_and_status
COMMENT 'Order and monetary metrics by payment method and order status, including each combination share of all orders.'
AS
SELECT
    payment_method,
    order_status,
    COUNT(*) AS total_orders,
    CAST(
        100.0 *
        COUNT(*) /
        NULLIF(SUM(COUNT(*)) OVER(), 0)
        AS DECIMAL(10, 2)
    ) AS pct_of_total_orders,
    CAST(
        100.0 *
        COUNT(*) /
        NULLIF(
            SUM(COUNT(*)) OVER(
                PARTITION BY payment_method
            ), 0)
        AS DECIMAL(10, 2)
    ) AS pct_within_payment_method,
    CAST(
        100.0 *
        COUNT(*) /
        NULLIF(
            SUM(COUNT(*)) OVER(
                PARTITION BY order_status
            ), 0)
        AS DECIMAL(10, 2)
    ) AS pct_within_order_status,
    CAST(
        COALESCE(SUM(tip), 0)
        AS DECIMAL(18, 2)
    ) AS total_tips,
    CAST(AVG(tip) AS DECIMAL(18, 2)) AS avg_tip_value,
    CAST(
        COALESCE(SUM(total_amount), 0)
        AS DECIMAL(18, 2)
    ) AS total_order_value,
    CAST(AVG(total_amount) AS DECIMAL(18, 2)) AS avg_cart_value,
    CAST(MIN(total_amount) AS DECIMAL(18, 2)) AS min_cart_value,
    CAST(MAX(total_amount) AS DECIMAL(18, 2)) AS max_cart_value
FROM silver_orders
GROUP BY
    payment_method,
    order_status;