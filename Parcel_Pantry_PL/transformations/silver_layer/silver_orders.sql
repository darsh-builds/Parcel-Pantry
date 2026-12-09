CREATE OR REFRESH STREAMING TABLE silver_orders
COMMENT "This is a silver table for orders, one not null order per row"
AS
SELECT *
FROM cleaned_orders
WHERE NULLIF(order_id, '') IS NOT NULL;