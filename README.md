# Parcel Pantry

Parcel Pantry uses **Databricks Lakeflow** and **Spark SQL** to turn monthly food delivery files into a three-page dashboard. It tracks order value, cancellations and the most popular dishes at each restaurant.

In the [incremental test](docs/runbook.md#3-add-january-2026), one January 2026 file added **1,580 orders** and brought the total to **18,725**. The 12 monthly counts for 2025 stayed unchanged. All data is synthetic.

[Run on Databricks](docs/runbook.md) · [Explore the SQL results](docs/analysis.md) · [Inspect the dataset](dataset/README.md) · [View the v1.0.0 release](https://github.com/darsh-builds/Parcel-Pantry/releases/tag/v1.0.0)

![Orders and Sales dashboard after the January update showing 18,725 orders, ₹6.98M placed, ₹6.46M delivered and a 6.89% cancellation rate](docs/images/dashboard-overview.png)

## How a ₹456 order can look like ₹912

One [sample order](dataset/orders/orders_2025_01.json#L8) contains two mini tiffins and a filter coffee. That’s **one bill, two line items and three units**. A direct join to the items repeats the ₹456 bill on both rows.

Summing those repeated bills across all 35,861 line items would overstate placed order value by [**120.22%**](docs/analysis.md#reproduce-the-double-count). The [Gold query](Parcel_Pantry_PL/transformations/gold_layer/gold_order_metrics.sql) groups the items by order ID before joining them back. Each bill contributes once.

| Sample results | Orders | Line items | Placed value | Delivered value |
| --- | ---: | ---: | ---: | ---: |
| January–December 2025 | 17,145 | 32,859 | ₹63,90,910 | ₹59,39,893 |
| January 2026 addition | 1,580 | 3,002 | ₹5,85,246 | ₹5,21,587 |
| **After the update** | **18,725** | **35,861** | **₹69,76,156** | **₹64,61,480** |

The ₹5,14,676 gap breaks down into ₹4,84,845 from cancellations and ₹29,831 from 78 orders still in progress. [See the breakdown by status](docs/analysis.md#where-did-the-difference-go).

## Verify the sample locally

Run this from the repository root with Python 3.9 or later. No packages or workspace credentials are needed.

```sh
python3 checks/verify_sample.py
```

The [script](checks/verify_sample.py) compares the input files with the [reference totals](dataset/expected_counts.json), checks for duplicate order IDs and missing references, and reproduces the double count. Run the [14 SQL checks](checks/reconcile.sql) separately in Databricks to verify the pipeline outputs.

## Medallion architecture

```mermaid
flowchart LR
    subgraph Bronze
        B1["Order stream"]
        B2["5 CSV lookups"]
    end
    subgraph Silver
        S1["Orders"]
        S2["Line items"]
        S3["5 dimensions"]
    end
    B1 --> S1
    S1 -->|EXPLODE| S2
    B2 --> S3
    S1 --> G["11 Gold views"]
    S2 --> G
    S3 --> G
    G --> D["3 dashboard pages"]
```

- [Bronze](Parcel_Pantry_PL/transformations/bronze_layer/) reads monthly JSON files from a Unity Catalog volume with `STREAM READ_FILES`. Five materialized views load the reference CSVs. Each record carries its source filename and ingestion time.
- [Silver](Parcel_Pantry_PL/transformations/silver_layer/) cleans identifiers, normalizes payment methods and statuses, parses timestamps and separates orders from their individual items.
- [Gold](Parcel_Pantry_PL/transformations/gold_layer/) supplies the [dashboard](dashboards/parcel_pantry.lvdash.json) with order trends, customer activity, delivery area metrics, dish rankings and agent rating bands. A [two-task Lakeflow job](docs/runbook.md#4-refresh-both-tasks-together) refreshes the dashboard after the pipeline succeeds.

> **Version 1 is append-only.** Each new file must contain new order IDs. The pipeline does not merge status changes, process deletions or deduplicate IDs across files.
