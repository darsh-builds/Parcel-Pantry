CREATE OR REFRESH MATERIALIZED VIEW bronze_menu_items AS
SELECT
    item_id,
    restaurant_id,
    item_name,
    price,
    category,
    CURRENT_TIMESTAMP() AS ingestion_timestamp,
    _metadata.file_name AS file_name
FROM READ_FILES(
    '/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_menu_items.csv',
    format => 'csv',
    header => true,
    schema => '
        item_id STRING,
        restaurant_id STRING,
        item_name STRING,
        price DOUBLE,
        category STRING
    '
);