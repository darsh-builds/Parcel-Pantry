# Parcel Pantry

Parcel Pantry is a Databricks project for tracking food delivery orders, order value, popular dishes, and cancellations. It uses fictional food-delivery data created to test the pipeline and demonstrate the dashboard.

## Dashboard Preview

The **Orders & Sales** page shows total orders, placed and delivered order value, cancellation rate, monthly order trends, and orders by status. The other two pages cover **Customers & Delivery Areas** and **Restaurants & Delivery Agents**.

![Parcel Pantry dashboard showing 18,725 orders, monthly order trends, and orders by status](docs/images/dashboard-overview.png)

## Architecture

- **Bronze:** Ingests monthly order JSON files and reference CSVs.
- **Silver:** Cleans the records and separates orders from their line items.
- **Gold:** Builds reporting views for the dashboard.

**v1 scope:** The pipeline ingests new order files. It does not apply updates to existing orders.

## How to Run

Use the fictional data in [`dataset/`](dataset/). You’ll need a Databricks workspace with Unity Catalog and a SQL warehouse for the dashboard.

See the [dataset README](dataset/README.md) for the file layout, what the data covers, and how the baseline and incremental batches are split.

1. **Set up the input volume.** Create or use the `projects` catalog, create the `parcel_pantry_schema` schema, and create a volume named `parcel_pantry_volume`. Inside `/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/`, create `dimensions/` and `orders/`.

   > You can use your own catalog, schema, volume name, or folder layout. Update every reference to any names or paths you change. Check the pipeline settings, the input paths and table references in the pipeline source, the data exploration notebook, and the dashboard dataset queries. Upload the files to the paths your pipeline reads from.

2. **Upload the baseline data.** Copy the five CSVs from [`dataset/dimensions/`](dataset/dimensions/) into the volume’s `dimensions/` folder. Copy the 12 monthly JSON files from [`dataset/orders/`](dataset/orders/) into the volume’s `orders/` folder. Leave the January 2026 file out for now.

3. **Run the pipeline.** Create a [Lakeflow Spark Declarative Pipeline](https://docs.databricks.com/aws/en/ldp/configure-pipeline) and add the Bronze, Silver, and Gold source files from [`Parcel_Pantry_PL/`](Parcel_Pantry_PL/). The exploration notebook is for inspecting data, not for running the pipeline. Set the default catalog to `projects` and the default schema to `parcel_pantry_schema`, or use the names you chose in step 1. Run the pipeline and verify that `gold_orders.total_orders` is **17,145**.

4. **Open the dashboard.** [Import the dashboard](https://docs.databricks.com/aws/en/dashboards/automate/import-export) using [`dashboards/parcel_pantry.lvdash.json`](dashboards/parcel_pantry.lvdash.json). Select a SQL warehouse, refresh the dashboard, and verify that **Total Orders** shows **17,145**.

5. **Test the incremental update.** Copy [`orders_2026_01.json`](dataset/refresh_only/orders_2026_01.json) into the volume’s `orders/` folder. Run the pipeline normally, without a full refresh, then refresh the dashboard. If you configured the job below, run it instead. Verify that the total rises by **1,580** to **18,725**, January 2026 appears in the monthly chart, and the previous months stay unchanged. A run with no new files should leave the total at **18,725**.

See [`dataset/expected_counts.json`](dataset/expected_counts.json) for the expected results before and after the update.

## Incremental Pipeline Test

With 12 monthly files loaded, the dashboard showed **17,145 orders**. After adding the January 2026 file and running a normal pipeline update, the total rose to **18,725**. January appeared in the Monthly Orders chart, and the previous months stayed unchanged.

**Before: 17,145 orders across 12 months**

![Dashboard before the incremental update: 17,145 orders from January to December 2025](docs/images/incremental-test-before.png)

**After: 18,725 orders, including 1,580 in January 2026**

![Dashboard after the incremental update: 18,725 orders, with January 2026 added](docs/images/incremental-test-after.png)

## Workflow Orchestration

To refresh the pipeline and dashboard together, publish the imported dashboard in Databricks and create a Lakeflow Job with two tasks:

1. `refresh_pipeline`: Runs the Parcel Pantry pipeline.
2. `refresh_dashboard`: Refreshes the published dashboard after `refresh_pipeline` succeeds.

Both tasks succeeded in the manual job run shown below.

![Successful Lakeflow job run: pipeline refresh followed by dashboard refresh](docs/images/lakeflow-job-run.png)