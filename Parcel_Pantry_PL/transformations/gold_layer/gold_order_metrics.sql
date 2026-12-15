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
    -- order frequency
    COUNT(*) AS total_orders,
    CAST(
        100.0 *
        TRY_DIVIDE(
            COUNT(1) FILTER (WHERE o.order_status = 'cancelled'),
            COUNT(*)
        ) AS DECIMAL(5, 2)
    ) AS cancellation_rate,

    -- tips
    CAST(
        COALESCE(SUM(o.tip), 0)
        AS DECIMAL(18, 2)
    ) AS total_tips,
    CAST(AVG(o.tip) AS DECIMAL(18, 2)) AS avg_tip_value,

    -- order value
    CAST(
        COALESCE(SUM(o.total_amount), 0)
        AS DECIMAL(18, 2)
    ) AS total_order_value,
    CAST(
        COALESCE(
            SUM(o.total_amount) FILTER (WHERE o.order_status = 'delivered'), 0
        ) AS DECIMAL(18, 2)
    ) AS delivered_order_value,
    CAST(AVG(o.total_amount) AS DECIMAL(18, 2)) AS avg_order_value,
    CAST(MIN(o.total_amount) AS DECIMAL(18, 2)) AS min_order_value,
    CAST(MAX(o.total_amount) AS DECIMAL(18, 2)) AS max_order_value,

    -- order units
    CAST(AVG(i.units_per_order) AS DECIMAL(10, 2)) AS avg_units_per_order,
    MIN(i.units_per_order) AS min_units_per_order,
    MAX(i.units_per_order) AS max_units_per_order,

    -- order line items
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

    -- order frequency
    COUNT(*) AS total_orders,
    CAST(
        100.0 *
        TRY_DIVIDE(COUNT(*), SUM(COUNT(*)) OVER())
        AS DECIMAL(5, 2)
    ) AS pct_of_total_orders,

    -- tips
    CAST(
        COALESCE(SUM(tip), 0)
        AS DECIMAL(18, 2)
    ) AS total_tips,
    CAST(AVG(tip) AS DECIMAL(10, 2)) AS avg_tip_value,

    -- payment method value
    CAST(
        COALESCE(SUM(total_amount), 0)
        AS DECIMAL(18, 2)
    ) AS total_order_value,
    CAST(
        COALESCE(
            SUM(total_amount) FILTER (WHERE order_status = 'delivered'), 0
        ) AS DECIMAL(18, 2)
    ) AS delivered_order_value,
    CAST(AVG(total_amount) AS DECIMAL(18, 2)) AS avg_cart_value,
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

    -- order frequency
    COUNT(*) AS total_orders,
    CAST(
        100.0 *
        TRY_DIVIDE(COUNT(*), SUM(COUNT(*)) OVER())
        AS DECIMAL(5, 2)
    ) AS pct_of_total_orders,

    -- tips
    CAST(
        COALESCE(SUM(tip), 0)
        AS DECIMAL(18, 2)
    ) AS total_tips,
    CAST(AVG(tip) AS DECIMAL(18, 2)) AS avg_tip_value,

    -- order status value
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
    -- calendar year and month
    EXTRACT(YEAR FROM order_ts) AS year,
    EXTRACT(MONTH FROM order_ts) AS month,

    -- order frequency
    COUNT(*) AS total_orders,
    CAST(
        100.0 *
        TRY_DIVIDE(COUNT(*), SUM(COUNT(*)) OVER())
        AS DECIMAL(5, 2)
    ) AS pct_of_total_orders,

    -- tips
    CAST(
        COALESCE(SUM(tip), 0)
        AS DECIMAL(18, 2)
    ) AS total_tips,
    CAST(AVG(tip) AS DECIMAL(18, 2)) AS avg_tip_value,

    -- monthly and yearly order value
    CAST(
        COALESCE(SUM(total_amount), 0)
        AS DECIMAL(18, 2)
    ) AS total_order_value,
    CAST(
        COALESCE(
            SUM(total_amount) FILTER (WHERE order_status = 'delivered'), 0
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
    -- payment method and order status
    payment_method,
    order_status,

    -- order frequency
    COUNT(*) AS total_orders,
    CAST(
        100.0 *
        TRY_DIVIDE(COUNT(*), SUM(COUNT(*)) OVER())
        AS DECIMAL(5, 2)
    ) AS pct_of_total_orders,
    CAST(
        100.0 *
        TRY_DIVIDE(
            COUNT(*),
            SUM(COUNT(*)) OVER(
                PARTITION BY payment_method
            )
        ) AS DECIMAL(5, 2)
    ) AS pct_within_payment_method,
    CAST(
        100.0 *
        TRY_DIVIDE(
            COUNT(*),
            SUM(COUNT(*)) OVER(
                PARTITION BY order_status
            )
        ) AS DECIMAL(5, 2)
    ) AS pct_within_order_status,

    -- tips
    CAST(
        COALESCE(SUM(tip), 0)
        AS DECIMAL(18, 2)
    ) AS total_tips,
    CAST(AVG(tip) AS DECIMAL(18, 2)) AS avg_tip_value,

    -- payment method and order status value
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


-- gold_orders_by_location
CREATE OR REFRESH MATERIALIZED VIEW gold_orders_by_location
COMMENT 'Order counts, share of all orders, and delivery and cancellation rates by delivery location, including known locations with no orders.'
AS
WITH
    orders_count AS (
        SELECT
            COUNT(DISTINCT order_id) AS total_orders
        FROM silver_orders
    ),
    location_agg AS (
        SELECT
            delivery_location_id,
            COUNT(DISTINCT order_id) AS total_orders_placed,
            COUNT(DISTINCT order_id)
                FILTER (WHERE order_status = 'delivered')
                AS total_delivered_orders,
            COUNT(DISTINCT order_id)
                FILTER (WHERE order_status = 'cancelled')
                AS total_cancelled_orders
        FROM silver_orders
        GROUP BY delivery_location_id
    )

SELECT
    l.location_id,
    l.area,
    l.city,
    l.state,
    COALESCE(a.total_orders_placed, 0) AS total_orders_placed,
    CAST(
        100.0 *
        TRY_DIVIDE(
            COALESCE(a.total_orders_placed, 0),
            oc.total_orders
        ) AS DECIMAL(5, 2)
    ) AS order_share_pct,
    COALESCE(a.total_delivered_orders, 0) AS total_delivered_orders,
    CAST(
        100.0 *
        TRY_DIVIDE(
            COALESCE(a.total_delivered_orders, 0),
            COALESCE(a.total_orders_placed, 0)
        ) AS DECIMAL(5, 2)
    ) AS delivery_rate_pct,
    COALESCE(a.total_cancelled_orders, 0) AS total_cancelled_orders,
    CAST(
        100.0 *
        TRY_DIVIDE(
            COALESCE(a.total_cancelled_orders, 0),
            COALESCE(a.total_orders_placed, 0)
        ) AS DECIMAL(5, 2)
    ) AS cancellation_rate_pct
FROM silver_locations l
LEFT JOIN location_agg a
    ON a.delivery_location_id = l.location_id
CROSS JOIN orders_count oc;