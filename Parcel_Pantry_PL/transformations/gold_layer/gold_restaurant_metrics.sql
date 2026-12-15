-- gold_restaurant_performance
CREATE OR REFRESH MATERIALIZED VIEW gold_restaurant_performance
COMMENT 'Order counts and rates, menu statistics, and most- and least-ordered dishes by restaurant.'
AS
WITH orders_count AS (
    SELECT
        COUNT(DISTINCT order_id) AS total_orders
    FROM silver_orders
),
restaurant_agg AS (
    SELECT
        restaurant_id,
        COUNT(DISTINCT o.order_id) AS total_orders_placed,
        COUNT(DISTINCT o.order_id)
            FILTER (WHERE o.order_status = 'delivered') AS total_orders_delivered,
        COUNT(DISTINCT o.order_id)
            FILTER (WHERE o.order_status = 'cancelled') AS total_orders_cancelled,
        COUNT(DISTINCT o.order_id)
            FILTER (
                WHERE o.order_status = 'preparing' OR
                    o.order_status = 'en route'
            ) AS total_orders_pending
    FROM silver_restaurants r
    LEFT JOIN silver_orders o
        USING (restaurant_id)
    GROUP BY restaurant_id
),
menu_item_agg AS (
    SELECT
        restaurant_id,
        COUNT(DISTINCT menu_item_id) AS total_menu_items,
        MIN(unit_price) AS min_item_price,
        MAX(unit_price) AS max_item_price,
        COUNT(DISTINCT menu_category) AS total_menu_categories
    FROM silver_menu_items
    GROUP BY restaurant_id
),
ordered_item_agg AS (
    SELECT
        mi.menu_item_id,
        mi.restaurant_id,
        mi.menu_item_name,
        COUNT(DISTINCT oi.order_id)
            FILTER (WHERE o.order_status <> 'cancelled') AS ordered_item_count,
        SUM(oi.unit_price * oi.quantity)
            FILTER (WHERE o.order_status <> 'cancelled') AS ordered_item_value
    FROM silver_menu_items mi
    LEFT JOIN silver_order_items oi
       ON mi.menu_item_id = oi.item_id
    LEFT JOIN silver_orders o
       USING (order_id)
    GROUP BY
        mi.menu_item_id,
        mi.restaurant_id,
        mi.menu_item_name
),
ranked_ordered_items AS (
    SELECT
        menu_item_id,
        restaurant_id,
        menu_item_name,
        ordered_item_count,
        ordered_item_value,
        ROW_NUMBER() OVER(
            PARTITION BY restaurant_id
            ORDER BY
                ordered_item_count DESC,
                ordered_item_value DESC,
                menu_item_id ASC
        ) AS most_ordered_item_rn,
        ROW_NUMBER() OVER(
            PARTITION BY restaurant_id
            ORDER BY
                ordered_item_count ASC,
                ordered_item_value DESC,
                menu_item_id ASC
        ) AS least_ordered_item_rn
    FROM ordered_item_agg
)

SELECT
    ra.restaurant_id,
    r.restaurant_name,
    ra.total_orders_placed,
    CAST(
        100.0 *
        TRY_DIVIDE(ra.total_orders_placed, oc.total_orders)
        AS DECIMAL(5, 2)
    ) AS placed_orders_pct,
    ra.total_orders_delivered,
    CAST(
        100.0 *
        TRY_DIVIDE(ra.total_orders_delivered, ra.total_orders_placed)
        AS DECIMAL(5, 2)
    ) AS delivered_orders_pct,
    ra.total_orders_cancelled,
    CAST(
        100.0 *
        TRY_DIVIDE(ra.total_orders_cancelled, ra.total_orders_placed)
        AS DECIMAL(5, 2)
    ) AS cancelled_orders_pct,
    ra.total_orders_pending,
    CAST(
        100.0 *
        TRY_DIVIDE(ra.total_orders_pending, ra.total_orders_placed)
        AS DECIMAL(5, 2)
    ) AS pending_orders_pct,
    ia.total_menu_items,
    ia.min_item_price,
    ia.max_item_price,
    ia.total_menu_categories,
    rmost.menu_item_name AS most_ordered_item,
    rmost.ordered_item_count AS most_ordered_item_order_count,
    rleast.menu_item_name AS least_ordered_item,
    rleast.ordered_item_count AS least_ordered_item_order_count
FROM restaurant_agg ra
LEFT JOIN silver_restaurants r
    USING (restaurant_id)
CROSS JOIN orders_count oc
LEFT JOIN menu_item_agg ia
    USING (restaurant_id)
LEFT JOIN ranked_ordered_items rmost
    ON ra.restaurant_id = rmost.restaurant_id
        AND rmost.most_ordered_item_rn = 1
        AND rmost.ordered_item_count > 0
LEFT JOIN ranked_ordered_items rleast
    ON ra.restaurant_id = rleast.restaurant_id
        AND rleast.least_ordered_item_rn = 1;