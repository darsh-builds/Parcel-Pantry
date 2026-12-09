CREATE OR REFRESH MATERIALIZED VIEW silver_customers
COMMENT 'Cleaned customer lookup with standardized IDs and no rows with missing or blank customer IDs.'
AS
SELECT
    TRIM(customer_id) AS customer_id,
    TRIM(name) AS customer_name,
    TRIM(email) AS customer_email,
    dob AS customer_dob,
    signup_date AS customer_signup_date,
    NULLIF(TRIM(location_id), '') AS customer_location_id
FROM bronze_customers
WHERE NULLIF(TRIM(customer_id), '') IS NOT NULL;