CREATE OR REFRESH MATERIALIZED VIEW gold_customers_summary
COMMENT 'Single-row summary of registered customer activity, repeat ordering, order frequency, delivered order value, and tips.'
AS
WITH order_metrics AS (
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders,
        SUM(total_amount) FILTER (WHERE order_status = 'delivered') AS delivered_order_value,
        SUM(tip) AS total_tips
    FROM silver_orders
    GROUP BY customer_id
),

customer_monetary AS (
    SELECT
        c.customer_id,
        COALESCE(o.total_orders, 0) AS total_orders,
        o.total_tips AS total_tips,
        o.delivered_order_value
    FROM silver_customers c
    LEFT JOIN order_metrics o
        ON c.customer_id = o.customer_id
)

SELECT
    -- customer activity
    COUNT(*) AS total_registered_customers,
    COUNT(*) FILTER (WHERE total_orders > 0) AS customers_with_orders,
    COUNT(*) FILTER (WHERE total_orders = 0) AS customers_without_orders,
    COUNT(*) FILTER (WHERE total_orders > 1) AS repeat_customers,
    CAST(
        100.0 *
        TRY_DIVIDE(
            COUNT(*) FILTER (WHERE total_orders > 1),
            COUNT(*) FILTER (WHERE total_orders > 0)
        ) AS DECIMAL(10, 2)
    ) AS repeat_order_rate,

    -- order frequency
    CAST(AVG(total_orders) AS DECIMAL(10, 2)) AS avg_orders_per_registered_customer,
    MAX(total_orders) AS max_orders_per_customer,

    -- customer value
    CAST(AVG(delivered_order_value) AS DECIMAL(18, 2)) AS avg_delivered_order_value_per_ordering_customer,
    CAST(MAX(delivered_order_value) AS DECIMAL(18, 2)) AS max_delivered_order_value_per_customer,

    -- tips
    CAST(AVG(total_tips) AS DECIMAL(18, 2)) AS avg_total_tips_per_ordering_customer
FROM customer_monetary;