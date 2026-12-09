CREATE OR REFRESH MATERIALIZED VIEW silver_delivery_agents
COMMENT 'Cleaned delivery agent lookup with trimmed IDs and no missing or blank agent IDs.'
AS
SELECT
    TRIM(agent_id) AS delivery_agent_id,
    TRIM(name) AS delivery_agent_name,
    TRIM(phone) AS delivery_agent_phone,
    rating AS delivery_agent_rating
FROM bronze_delivery_agents
WHERE NULLIF(TRIM(agent_id), '') IS NOT NULL;