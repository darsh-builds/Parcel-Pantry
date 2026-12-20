# Order status update: preparing to delivered

This is the first Parcel Pantry v2 acceptance test. It tests an **update to an existing order**, not an append. Auto CDC is not implemented in this branch yet.

## Baseline and input

1. In an isolated v2 environment, load the 12 original monthly batches and the [January 2026 batch](../../dataset/refresh_only/orders_2026_01.json). Verify the `after_refresh` totals in [expected_counts.json](../../dataset/expected_counts.json).
2. Confirm that the current-state target contains exactly one row for `SYN-ORD-202601-01531`: status `preparing`, original order timestamp `2026-01-31T15:31:57Z`, and placed value ₹224.
3. Once the v2 CDC flow exists and its target is seeded, process [order-delivered.jsonl](order-delivered.jsonl) once through the **v2 CDC input only**. Do not copy it to the v1 `orders/` folder. Use `order_id` as the key and the parsed UTC `event_timestamp` as the sequence value. For this fixture, use the order's original `timestamp` as the seed row's sequence value. The update's `event_timestamp` is later; the original `timestamp` is unchanged. The JSONL is a full order record plus the event timestamp; only status changes among the original fields.

## Pass criteria

| Check | Before | After |
| --- | ---: | ---: |
| Current rows for this order ID | 1 | 1 |
| Order status | preparing | delivered |
| Total orders | 18,725 | 18,725 |
| Preparing orders | 41 | 40 |
| Delivered orders | 17,357 | 17,358 |
| Placed order value (INR) | 69,76,156 | 69,76,156 |
| Delivered order value (INR) | 64,61,480 | 64,61,704 |

The order's items, tip, original timestamp, and placed amount must be unchanged. Check the aggregate results before any display rounding. Changes of `+1` delivered and `−1` preparing must not increase the order count or duplicate line items.
