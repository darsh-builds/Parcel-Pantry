# Parcel Pantry Dataset

Fictional food-delivery data set in India. Order values are in INR. The dataset contains no real customer or transaction records.

| Path | Contents |
| --- | --- |
| `dimensions/` | Five CSVs for customers, delivery agents, locations, menu items, and restaurants. |
| `orders/` | Twelve monthly JSON files covering January to December 2025, with 17,145 orders. Each line is one order with its ordered items. |
| `refresh_only/` | One January 2026 JSON file containing 1,580 new orders for the incremental test. |
| `expected_counts.json` | Reference counts and totals for validating the baseline and updated results. |

Load `dimensions/` and `orders/` first. Add the January file to the input volume’s `orders/` folder only after the baseline run. The expected total after that update is **18,725 orders**.

Cancelled orders retain their original placed amount. Delivered order value counts only orders marked `delivered`.