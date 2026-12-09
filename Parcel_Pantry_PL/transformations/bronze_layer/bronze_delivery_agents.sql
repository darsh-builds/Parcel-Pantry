CREATE OR REFRESH MATERIALIZED VIEW bronze_delivery_agents AS
SELECT
    agent_id,
    name,
    phone,
    rating,
    CURRENT_TIMESTAMP() AS ingestion_timestamp,
    _metadata.file_name AS file_name
FROM READ_FILES(
    '/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_delivery_agents.csv',
    format => 'csv',
    header => true,
    schema => '
        agent_id STRING,
        name STRING,
        phone STRING,
        rating DOUBLE
    '
);