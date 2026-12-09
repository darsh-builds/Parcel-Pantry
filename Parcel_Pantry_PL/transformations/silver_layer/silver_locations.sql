CREATE OR REFRESH MATERIALIZED VIEW silver_locations
COMMENT 'Cleaned location lookup with trimmed IDs and address fields, excluding rows with missing or blank location IDs.'
AS
SELECT
    TRIM(location_id) AS location_id,
    TRIM(area) AS area,
    TRIM(city) AS city,
    TRIM(state) AS state,
    latitude,
    longitude
FROM bronze_locations
WHERE NULLIF(TRIM(location_id), '') IS NOT NULL;