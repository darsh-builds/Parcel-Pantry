-- Run as a query against the pipeline's output schema, outside the pipeline.
-- Use 'initial' for the 2025 load. Use 'after_refresh' for both subsequent runs.
WITH run AS (
    SELECT 'initial' AS stage
    -- SELECT 'after_refresh' AS stage
),
-- Compare each month separately so offsetting changes cannot hide in a grand total.
expected_months(yr, mo, orders) AS (
    VALUES
        (2025, 1, 1240), (2025, 2, 1135), (2025, 3, 1460), (2025, 4, 1330),
        (2025, 5, 1510), (2025, 6, 1380), (2025, 7, 1180), (2025, 8, 1495),
        (2025, 9, 1420), (2025, 10, 1790), (2025, 11, 1530), (2025, 12, 1675),
        (2026, 1, 1580)
),
monthly_target AS (
    SELECT yr, mo, orders
    FROM expected_months CROSS JOIN run
    WHERE yr = 2025 OR stage = 'after_refresh'
),
monthly_errors AS (
    SELECT COUNT(*) AS mismatches
    FROM monthly_target t
    FULL OUTER JOIN gold_monthly_orders m ON m.year = t.yr AND m.month = t.mo
    WHERE t.orders IS NULL OR m.total_orders IS NULL OR m.total_orders <> t.orders
),
-- Expected values come from dataset/expected_counts.json. Rates are in percent.
checks(metric, actual, initial_value, refreshed_value) AS (
    SELECT 'Silver orders', COUNT(*), 17145, 18725 FROM silver_orders
    UNION ALL
    SELECT 'Distinct order IDs', COUNT(DISTINCT order_id), 17145, 18725 FROM silver_orders
    UNION ALL
    SELECT 'Silver line items', COUNT(*), 32859, 35861 FROM silver_order_items
    UNION ALL
    SELECT 'Gold summary rows', COUNT(*), 1, 1 FROM gold_orders
    UNION ALL
    SELECT 'Gold orders', SUM(total_orders), 17145, 18725 FROM gold_orders
    UNION ALL
    SELECT 'Placed value (INR)', SUM(total_order_value), 6390910, 6976156 FROM gold_orders
    UNION ALL
    SELECT 'Delivered value (INR)', SUM(delivered_order_value), 5939893, 6461480 FROM gold_orders
    UNION ALL
    SELECT 'Tips (INR)', SUM(total_tips), 80405, 87170 FROM gold_orders
    UNION ALL
    SELECT 'Cancellation rate (%)', MAX(cancellation_rate), 7.00, 6.89 FROM gold_orders
    UNION ALL
    SELECT 'Cancelled orders', SUM(total_orders), 1200, 1290
    FROM gold_orders_by_order_status WHERE order_status = 'cancelled'
    UNION ALL
    SELECT 'Delivered orders', SUM(total_orders), 15945, 17357
    FROM gold_orders_by_order_status WHERE order_status = 'delivered'
    UNION ALL
    SELECT 'Pending orders', COALESCE(SUM(total_orders), 0), 0, 78
    FROM gold_orders_by_order_status WHERE order_status IN ('preparing', 'en route')
    UNION ALL
    SELECT 'Monthly rows', COUNT(*), 12, 13 FROM gold_monthly_orders
    UNION ALL
    SELECT 'Monthly count mismatches', mismatches, 0, 0 FROM monthly_errors
),
results AS (
    SELECT
        stage, metric, actual,
        CASE stage
            WHEN 'initial' THEN initial_value
            WHEN 'after_refresh' THEN refreshed_value
        END AS expected
    FROM checks CROSS JOIN run
)
SELECT stage, metric, actual, expected,
       CASE WHEN actual = expected THEN 'PASS' ELSE 'FAIL' END AS result
FROM results
ORDER BY result, metric;
