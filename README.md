# Parcel Pantry

Parcel Pantry is a Databricks project for tracking food delivery orders, sales, popular dishes, and cancellations. The project uses fictional order, customer, and restaurant data I created to test the pipeline and demonstrate the dashboard.

## Dashboard Preview

The Orders & Sales page shows total orders, placed and delivered order value, and the cancellation rate. It also shows how order volume changes month to month and how orders break down by status.

![Parcel Pantry dashboard showing 6,603 orders, monthly order trends, and orders by status](docs/images/dashboard-overview.png)

## Architecture

- **Bronze:** Ingests monthly order JSON files and reference CSVs.
- **Silver:** Cleans the records and separates orders from their line items.
- **Gold:** Builds reporting views for the dashboard’s three pages: Orders & Sales, Customers & Delivery Areas, and Restaurants & Delivery Agents.

## How to Run

This project uses the fictional food-delivery data in [`dataset/`](dataset/). You’ll need a Databricks workspace with Unity Catalog and SQL compute for the dashboard.

1. **Set up the input volume.** Create or use the `projects` catalog, create the `parcel_pantry_schema` schema, and create a volume named `parcel_pantry_volume`. In `/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/`, create `dimensions/` and `orders/`.
   > The names and folder layout above are the defaults used by this project. You can use your own catalog, schema, volume name, or folder layout instead. If you do, update every reference to the original names and paths throughout the project. Check the pipeline’s default catalog and schema, the input paths in the pipeline source, and the catalog and schema references in the dashboard dataset queries. Upload the files to the same paths your pipeline reads from.
2. **Upload the baseline data.** Copy the five CSV files from [`dataset/dimensions/`](dataset/dimensions/) into the volume’s `dimensions/` folder. Copy the 12 JSON files from [`dataset/orders/`](dataset/orders/) into the volume’s `orders/` folder. Leave the January 2026 file out for now.
3. **Run the pipeline.** Create a [Lakeflow Spark Declarative Pipeline](https://docs.databricks.com/aws/en/ldp/configure-pipeline) using the source files in [`Parcel_Pantry_PL/`](Parcel_Pantry_PL/). Set `projects` as the default catalog and `parcel_pantry_schema` as the default schema. Run the pipeline and check that `gold_orders.total_orders` is **17,145**.
4. **Open the dashboard.** [Import the dashboard file](https://docs.databricks.com/aws/en/dashboards/automate/import-export) from [`dashboards/parcel_pantry.lvdash.json`](dashboards/parcel_pantry.lvdash.json). Select a SQL warehouse, run the dashboard, and confirm that **Total Orders** also shows **17,145**.
5. **Test the incremental update.** Copy [`orders_2026_01.json`](dataset/refresh_only/orders_2026_01.json) from [`dataset/refresh_only/`](dataset/refresh_only/) into the same volume `orders/` folder. Run the pipeline normally, without a full refresh, and refresh the dashboard. If you’ve set up the two-task job described below, run that job instead. The total should rise by **1,580** to **18,725**, with January 2026 added to the monthly chart and the earlier months unchanged. A rerun with no new files should leave the total at **18,725**.

See [`dataset/expected_counts.json`](dataset/expected_counts.json) for the expected counts before and after the update.

## Incremental pipeline test

With 12 monthly files loaded, the dashboard showed **5,963 orders**. I added a 13th file containing **640 January 2026 orders** and ran a normal pipeline update, without a full refresh. The dashboard total rose to **6,603**, January 2026 appeared in the monthly chart, and the previous months stayed unchanged.

**Before: 5,963 orders across 12 months**

![Dashboard before the incremental update: 5,963 orders from January to December 2025](docs/images/incremental-test-before.png)

**After: 6,603 orders, including 640 in January 2026**

![Dashboard after the incremental update: 6,603 orders, with January 2026 added](docs/images/incremental-test-after.png)

Running the pipeline again without adding a new file kept the total at **6,603**.

## Workflow orchestration

A Lakeflow Job refreshes the pipeline first, then refreshes the published dashboard. The manual test run completed successfully for both tasks.

![Successful Lakeflow job run: pipeline refresh followed by dashboard refresh](docs/images/lakeflow-job-run.png)