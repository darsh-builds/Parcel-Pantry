CREATE OR REFRESH MATERIALIZED VIEW bronze_restaurants AS
SELECT
    restaurant_id,
    name,
    cuisines,
    location_id,
    rating,
    delivery_fee,
    CURRENT_TIMESTAMP() AS ingestion_timestamp,
    _metadata.file_name AS file_name
FROM READ_FILES(
    '/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_restaurants.csv',
    format => 'csv',
    header => true,
    schema => '
        restaurant_id STRING,
        name STRING,
        cuisines STRING,
        location_id STRING,
        rating DOUBLE,
        delivery_fee DOUBLE
    '
);