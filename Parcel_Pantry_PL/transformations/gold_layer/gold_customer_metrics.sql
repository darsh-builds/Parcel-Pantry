-- gold_customers_summary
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
    COUNT(*) AS total_registered_customers,
    COUNT(*) FILTER (WHERE total_orders > 0) AS customers_with_orders,
    COUNT(*) FILTER (WHERE total_orders = 0) AS customers_without_orders,
    COUNT(*) FILTER (WHERE total_orders > 1) AS repeat_customers,
    CAST(
        100.0 *
        TRY_DIVIDE(
            COUNT(*) FILTER (WHERE total_orders > 1),
            COUNT(*) FILTER (WHERE total_orders > 0)
        ) AS DECIMAL(5, 2)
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
        monthly_signup_count - LAG(
            monthly_signup_count, 1) OVER (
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
        TRY_DIVIDE(cumulative_registered_customers, SUM(monthly_signup_count) OVER ()) AS DECIMAL(5, 2)
    ) AS cumulative_signup_share_pct,
    CAST(
        100.0 *
        TRY_DIVIDE(signup_count_change, previous_month_registered_customers) AS DECIMAL(10, 2)
    ) AS monthly_growth_rate
FROM cummulative_monthly_signups;


-- gold_customers_by_location
CREATE OR REFRESH MATERIALIZED VIEW gold_customers_by_location
COMMENT 'Registered customer counts, share of registrations, and share of customers who placed an order, grouped by known customer location, including locations with zero registrations.'
AS
WITH customers_by_order AS (
    SELECT
        c.customer_location_id,
        COUNT(DISTINCT c.customer_id) AS registered_customers,
        COUNT(DISTINCT c.customer_id)
            FILTER (WHERE o.order_id IS NOT NULL) AS active_customers
    FROM silver_customers c
    LEFT JOIN silver_orders o
        USING (customer_id)
    GROUP BY c.customer_location_id
)

SELECT
    l.location_id AS customer_location_id,
    l.area,
    l.city,
    l.state,
    COALESCE(co.registered_customers, 0) AS registered_customers,
    COALESCE(co.active_customers, 0) AS active_customers,
    CAST(
        100.0 *
        TRY_DIVIDE(
            COALESCE(co.registered_customers, 0),
            SUM(COALESCE(co.registered_customers, 0)) OVER()
        ) AS DECIMAL(5, 2)
    ) AS customer_concentration_pct,
    CAST(
        100.0 *
        TRY_DIVIDE(co.active_customers, co.registered_customers)
        AS DECIMAL(5, 2)
    ) AS activation_rate
FROM customers_by_order co
RIGHT JOIN silver_locations l
    ON co.customer_location_id = l.location_id;