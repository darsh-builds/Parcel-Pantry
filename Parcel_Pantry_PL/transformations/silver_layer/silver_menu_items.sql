CREATE OR REFRESH MATERIALIZED VIEW silver_menu_items
COMMENT 'Cleaned menu item lookup with trimmed IDs and standardized categories.'
AS
SELECT
    TRIM(item_id) AS menu_item_id,
    NULLIF(TRIM(restaurant_id), '') AS restaurant_id,
    TRIM(item_name) AS menu_item_name,
    price AS unit_price,
    NULLIF(LOWER(TRIM(category)), '') AS menu_category
FROM bronze_menu_items
WHERE NULLIF(TRIM(item_id), '') IS NOT NULL;