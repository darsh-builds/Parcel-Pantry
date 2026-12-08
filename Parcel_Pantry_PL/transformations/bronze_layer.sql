-- bronze_orders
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

-- bronze_customers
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

-- bronze_delivery_agents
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

-- bronze_locations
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

-- bronze_menu_items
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

-- bronze_restaurants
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