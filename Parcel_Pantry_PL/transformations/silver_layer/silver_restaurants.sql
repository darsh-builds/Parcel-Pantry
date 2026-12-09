CREATE OR REFRESH MATERIALIZED VIEW silver_restaurants
COMMENT 'Cleaned restaurant lookup with trimmed IDs and no missing or blank restaurant IDs.'
AS
SELECT
    TRIM(restaurant_id) AS restaurant_id,
    TRIM(name) AS restaurant_name,
    TRIM(cuisines) AS restaurant_cuisines,
    NULLIF(TRIM(location_id), '') AS restaurant_location_id,
    rating AS restaurant_rating,
    delivery_fee AS restaurant_delivery_fee
FROM bronze_restaurants
WHERE NULLIF(TRIM(restaurant_id), '') IS NOT NULL;