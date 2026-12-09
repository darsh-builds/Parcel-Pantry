CREATE OR REFRESH MATERIALIZED VIEW flagged_orders
COMMENT "This is a flagged orders table for null orders"
AS
SELECT
    *,
    CASE
        WHEN order_id IS NULL
            THEN 'order_id is null'
        WHEN order_id = ''
            THEN 'order_id is empty'
        ELSE 'order_id is spaces only'
    END AS flag_reason
FROM cleaned_orders
WHERE NULLIF(order_id, '') IS NULL;