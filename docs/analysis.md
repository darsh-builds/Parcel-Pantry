# Reading the dashboard

[Project overview](../README.md) · [Run the pipeline](runbook.md) · [Dashboard export](../dashboards/parcel_pantry.lvdash.json)

These queries use the output schema after the January 2026 update. All figures describe the fictional sample. Amounts are in INR and use the recorded order total. Tips are tracked separately.

## Where did the difference go?

The **Orders & Sales** page rounds its value cards to millions. The [status view](../Parcel_Pantry_PL/transformations/gold_layer/gold_order_metrics.sql) gives the exact amounts behind those cards.

```sql
SELECT order_status, total_orders, total_order_value
FROM gold_orders_by_order_status
ORDER BY total_orders DESC;
```

| Status | Orders | Placed value |
| --- | ---: | ---: |
| Delivered | 17,357 | ₹64,61,480 |
| Cancelled | 1,290 | ₹4,84,845 |
| Preparing | 41 | ₹15,573 |
| En route | 37 | ₹14,258 |
| **All orders** | **18,725** | **₹69,76,156** |

Cancelled orders keep their placed amount. The other 78 undelivered orders were still open at the end of the sample, so treating the entire difference as cancellations would overstate cancelled value by ₹29,831.

## Which area should operations investigate first?

On **Customers & Delivery Areas**, the answer depends on whether the team is trying to reduce the number of affected orders or understand how often an order is cancelled.

```sql
WITH areas AS (
    SELECT area, total_orders_placed, total_cancelled_orders, cancellation_rate_pct,
           RANK() OVER (ORDER BY total_cancelled_orders DESC) AS volume_rank,
           RANK() OVER (ORDER BY cancellation_rate_pct DESC) AS rate_rank
    FROM gold_orders_by_location
    WHERE total_orders_placed > 0
)
SELECT area, total_orders_placed, total_cancelled_orders, cancellation_rate_pct
FROM areas
WHERE volume_rank = 1 OR rate_rank = 1
ORDER BY total_cancelled_orders DESC;
```

| Delivery area | Placed | Cancelled | Cancellation rate |
| --- | ---: | ---: | ---: |
| Talav Bazaar | 3,030 | 196 | 6.47% |
| Purani Mandi | 799 | 68 | 8.51% |

Talav Bazaar had the most cancellations despite a rate below the overall 6.89%. Purani Mandi had the highest rate. The [location query](../Parcel_Pantry_PL/transformations/gold_layer/gold_order_metrics.sql) uses the delivery address. The [customer view](../Parcel_Pantry_PL/transformations/gold_layer/gold_customer_metrics.sql) groups registrations by the customer’s registered location.

The same page reports a **91.99% repeat order rate**. Of 320 registered customers, 287 placed an order and 264 placed more than one. The denominator is 287, and all order statuses count.

## What makes a dish popular?

On **Restaurants & Delivery Agents**, the busiest restaurant was Railway Society Tiffin Room with 1,837 orders. Its most popular dish, masala dosa, appeared in **983 distinct non-cancelled orders**. Ordering two portions in a single order adds one to this count.

```sql
SELECT restaurant_name, total_orders_placed,
       most_ordered_item, most_ordered_item_order_count
FROM gold_restaurant_performance
ORDER BY total_orders_placed DESC, restaurant_id
LIMIT 1;
```

The [ranking query](../Parcel_Pantry_PL/transformations/gold_layer/gold_restaurant_metrics.sql) ranks dishes within each restaurant. Ties go to the higher item value summed across eligible orders, then the lower menu item ID. The [agent chart](../Parcel_Pantry_PL/transformations/gold_layer/gold_delivery_agent_metrics.sql) counts agents by rating band, including an unrated group.

## Reproduce the double count

The [order summary](../Parcel_Pantry_PL/transformations/gold_layer/gold_order_metrics.sql) aggregates line items per order before joining them. The query below deliberately skips that step for comparison.

```sql
WITH raw_join AS (
    SELECT SUM(o.total_amount) AS repeated_value
    FROM silver_orders o
    JOIN silver_order_items i USING (order_id)
)
SELECT g.total_order_value AS placed_value,
       r.repeated_value,
       ROUND(100.0 * (r.repeated_value - g.total_order_value)
             / NULLIF(g.total_order_value, 0), 2) AS overstatement_pct
FROM gold_orders g CROSS JOIN raw_join r;
```

The raw join produces ₹1,53,62,831 against the correct ₹69,76,156. The extra ₹83,86,675 comes entirely from repeating bills across their item rows.
