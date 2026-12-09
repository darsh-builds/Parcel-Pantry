CREATE OR REFRESH STREAMING TABLE bronze_orders
AS
SELECT
    agent_id,
    customer_id,
    delivery_location_id,
    items_ordered,
    order_id,
    order_status,
    payment_method,
    restaurant_id,
    timestamp AS order_timestamp,
    tip,
    total_amount,
    CURRENT_TIMESTAMP() AS ingestion_timestamp,
    _metadata.file_name AS file_name
FROM STREAM READ_FILES(
    '/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/orders/',
    format => 'json',
    schema => '
        agent_id STRING,
        customer_id STRING,
        delivery_location_id STRING,
        items_ordered ARRAY<
            STRUCT<
                item_id STRING,
                item_name STRING,
                price DOUBLE,
                quantity BIGINT
            >
        >,
        order_id STRING,
        order_status STRING,
        payment_method STRING,
        restaurant_id STRING,
        timestamp STRING,
        tip DOUBLE,
        total_amount DOUBLE
    '
);