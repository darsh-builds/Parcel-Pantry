CREATE OR REFRESH MATERIALIZED VIEW silver_order_items
COMMENT 'One row per entry in the items_ordered array, linked to its parent order by order_id.'
AS
SELECT
    o.order_id,
    NULLIF(TRIM(e.item.item_id), '') AS item_id,
    TRIM(e.item.item_name) AS item_name,
    e.item.price AS unit_price,
    e.item.quantity
FROM silver_orders o
CROSS JOIN LATERAL EXPLODE(o.items_ordered) AS e(item);