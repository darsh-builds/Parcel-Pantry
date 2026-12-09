CREATE OR REFRESH MATERIALIZED VIEW bronze_locations AS
SELECT
    location_id,
    area,
    city,
    state,
    latitude,
    longitude,
    CURRENT_TIMESTAMP() AS ingestion_timestamp,
    _metadata.file_name AS file_name
FROM READ_FILES(
    '/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_locations.csv',
    format => 'csv',
    header => true,
    schema => '
        location_id STRING,
        area STRING,
        city STRING,
        state STRING,
        latitude DOUBLE,
        longitude DOUBLE
    '
);