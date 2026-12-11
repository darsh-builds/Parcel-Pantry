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
        customer_id,
        COALESCE(o.total_orders, 0) AS total_orders,
        o.total_tips,
        o.delivered_order_value
    FROM silver_customers c
    LEFT JOIN order_metrics o
        USING (customer_id)
)

SELECT
    -- customer activity
    COUNT(*) AS monthly_signup_count,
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

-- gold_monthly_customers
CREATE OR REFRESH MATERIALIZED VIEW gold_monthly_customers
COMMENT 'Monthly customer signups, cumulative registrations, and month-over-month signup growth.'
AS
WITH monthly_signups AS (
    SELECT
        EXTRACT(YEAR FROM customer_signup_date) AS signup_year,
        EXTRACT(MONTH FROM customer_signup_date) AS signup_month,
        COUNT(DISTINCT customer_id) AS monthly_signup_count
    FROM silver_customers
    WHERE customer_signup_date IS NOT NULL
    GROUP BY
        EXTRACT(YEAR FROM customer_signup_date),
        EXTRACT(MONTH FROM customer_signup_date)
),
cummulative_monthly_signups AS (
    SELECT
        *,
        SUM(monthly_signup_count) OVER (
            ORDER BY signup_year, signup_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_registered_customers,
        LAG(monthly_signup_count, 1) OVER (
            ORDER BY signup_year, signup_month
        ) AS previous_month_registered_customers,
        monthly_signup_count -
        LAG(monthly_signup_count, 1) OVER (
            ORDER BY signup_year, signup_month
        ) AS signup_count_change
    FROM monthly_signups
)

SELECT
    signup_year,
    signup_month,
    monthly_signup_count,
    cumulative_registered_customers,
    signup_count_change,
    CAST(
        100.0 *
        TRY_DIVIDE(cumulative_registered_customers, SUM(monthly_signup_count) OVER ()) AS DECIMAL(10, 2)
    ) AS cumulative_signup_share_pct,
    CAST(
        100.0 *
        TRY_DIVIDE(signup_count_change, previous_month_registered_customers) AS DECIMAL(10, 2)
    ) AS monthly_growth_rate
FROM cummulative_monthly_signups;