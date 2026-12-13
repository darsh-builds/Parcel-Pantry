-- gold_delivery_agents
CREATE OR REFRESH MATERIALIZED VIEW gold_delivery_agents
COMMENT 'Single-row summary of delivery agent counts and percentages by rating band, including unrated agents.'
AS
WITH delivery_agents_count AS (
    SELECT
        COUNT(*) AS total_delivery_agents,
        COUNT(*) FILTER (
            WHERE
                delivery_agent_rating > 4 AND
                delivery_agent_rating <= 5
        ) AS rating_4_to_5_agent_count,
        COUNT(*) FILTER (
            WHERE
                delivery_agent_rating > 3 AND
                delivery_agent_rating <= 4
        ) AS rating_3_to_4_agent_count,
        COUNT(*) FILTER (
            WHERE
                delivery_agent_rating > 2 AND
                delivery_agent_rating <= 3
        ) AS rating_2_to_3_agent_count,
        COUNT(*) FILTER (WHERE delivery_agent_rating <= 2) AS rating_0_to_2_agent_count,
        COUNT(*) FILTER (WHERE delivery_agent_rating IS NULL) AS unrated_agent_count
    FROM silver_delivery_agents
)

SELECT
    total_delivery_agents,
    rating_4_to_5_agent_count,
    CAST(
        100.0 *
        TRY_DIVIDE(rating_4_to_5_agent_count, total_delivery_agents)
        AS DECIMAL(5, 2)
    ) AS rating_4_to_5_agent_pct,
    rating_3_to_4_agent_count,
    CAST(
        100.0 *
        TRY_DIVIDE(rating_3_to_4_agent_count, total_delivery_agents)
        AS DECIMAL(5, 2)
    ) AS rating_3_to_4_agent_pct,
    rating_2_to_3_agent_count,
    CAST(
        100.0 *
        TRY_DIVIDE(rating_2_to_3_agent_count, total_delivery_agents)
        AS DECIMAL(5, 2)
    ) AS rating_2_to_3_agent_pct,
    rating_0_to_2_agent_count,
    CAST(
        100.0 *
        TRY_DIVIDE(rating_0_to_2_agent_count, total_delivery_agents)
        AS DECIMAL(5, 2)
    ) AS rating_0_to_2_agent_pct,
    unrated_agent_count,
    CAST(
        100.0 *
        TRY_DIVIDE(unrated_agent_count, total_delivery_agents)
        AS DECIMAL(5, 2)
    ) AS unrated_agent_pct
FROM delivery_agents_count;