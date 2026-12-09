CREATE OR REFRESH STREAMING TABLE cleaned_orders
COMMENT 'Cleans orders from bronze_orders: trims IDs, standardizes payment methods and statuses, parses timestamps, and excludes rows with missing or blank order IDs.'
AS
SELECT
    NULLIF(TRIM(agent_id), '') AS delivery_agent_id,
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(TRIM(delivery_location_id), '') AS delivery_location_id,
    items_ordered,
    TRIM(order_id) AS order_id,
    CASE
        WHEN LOWER(TRIM(payment_method)) IN (
            'cash',
            'upi',
            'card',
            'wallet'
        ) THEN LOWER(TRIM(payment_method))
        ELSE 'Unknown Payment Method'
    END AS payment_method,
    CASE
        WHEN LOWER(TRIM(order_status)) IN (
            'cancelled',
            'en route',
            'delivered',
            'preparing'
        ) THEN LOWER(TRIM(order_status))
        ELSE 'Unknown Order Status'
    END AS order_status,
    NULLIF(TRIM(restaurant_id), '') AS restaurant_id,
    TRY_CAST(order_timestamp AS TIMESTAMP) AS order_ts,
    tip,
    total_amount
FROM STREAM(bronze_orders)
WHERE NULLIF(TRIM(order_id), '') IS NOT NULL;