CREATE OR REFRESH MATERIALIZED VIEW bronze_customers AS
SELECT
    customer_id,
    name,
    email,
    dob,
    signup_date,
    location_id,
    CURRENT_TIMESTAMP() AS ingestion_timestamp,
    _metadata.file_name AS file_name
FROM READ_FILES(
    '/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/dimensions/dim_customers.csv',
    format => 'csv',
    header => true,
    schema => '
        customer_id STRING,
        name STRING,
        email STRING,
        dob DATE,
        signup_date DATE,
        location_id STRING
    '
);