# Run Parcel Pantry on Databricks

[Project overview](../README.md) · [Sample files](../dataset/README.md) · [Dashboard queries](analysis.md)

Use a Databricks workspace with Unity Catalog, access to Lakeflow Spark Declarative Pipelines and a SQL warehouse. Start with an empty input location and a dedicated output schema so earlier runs cannot affect the counts.

## 1. Prepare the inputs

The project uses these defaults. Create the catalog, schema and volume if needed, or use an isolated copy with your own names.

| Setting | Default |
| --- | --- |
| Catalog | `projects` |
| Schema | `parcel_pantry_schema` |
| Volume | `parcel_pantry_volume` |
| Volume root | `/Volumes/projects/parcel_pantry_schema/parcel_pantry_volume/` |

If you change the defaults, update the paths in the [Bronze SQL](../Parcel_Pantry_PL/transformations/bronze_layer/), the pipeline target, and the `USE CATALOG` and `USE SCHEMA` statements in the [dashboard datasets](../dashboards/parcel_pantry.lvdash.json). Adjust the [exploration notebook](../Parcel_Pantry_PL/explorations/data_exploration.py) if you use it.

Under the volume root, create two folders and upload the files directly into them.

| Destination | First upload |
| --- | --- |
| `dimensions/` | All five [reference CSVs](../dataset/dimensions/) |
| `orders/` | The 12 [monthly JSON files for 2025](../dataset/orders/) |

Keep [January 2026](../dataset/refresh_only/orders_2026_01.json) outside the input path until step 3. Each line in an order file is a complete JSON object with a nested `items_ordered` array.

## 2. Run the baseline

1. Bring the [transformations](../Parcel_Pantry_PL/transformations/) into the workspace. [Configure a Lakeflow pipeline](https://docs.databricks.com/aws/en/ldp/configure-pipeline) with all 17 SQL files across Bronze, Silver and Gold. Exclude the exploration notebook and the `checks/` directory.
2. Select the target catalog and schema from step 1. Use UTC to match the sample timestamps and run a triggered update.
3. In the SQL editor, select the same catalog and schema. Run [reconcile.sql](../checks/reconcile.sql) with `SELECT 'initial' AS stage`. All **14 checks** should return `PASS`. Failures appear first with actual and expected values.
4. [Import the dashboard](https://docs.databricks.com/aws/en/dashboards/automate/import-export) from [parcel_pantry.lvdash.json](../dashboards/parcel_pantry.lvdash.json), select a SQL warehouse and refresh. The **Orders & Sales** page should show 17,145 orders.

![Baseline dashboard with 17,145 orders across January to December 2025](images/incremental-test-before.png)

## 3. Add January 2026

Copy [orders_2026_01.json](../dataset/refresh_only/orders_2026_01.json) into the same volume’s `orders/` folder. Run a normal update on the existing pipeline. Leave full refresh off to preserve its state. Refresh the dashboard after the pipeline succeeds.

In [reconcile.sql](../checks/reconcile.sql), comment out `SELECT 'initial' AS stage`, uncomment `SELECT 'after_refresh' AS stage`, and rerun the query. Repeat the normal update once with no new files and run the same query again. Both runs should pass all 14 checks.

| Check | Baseline | With January | No new files |
| --- | ---: | ---: | ---: |
| Distinct order IDs | 17,145 | 18,725 | 18,725 |
| Line items | 32,859 | 35,861 | 35,861 |
| Calendar months | 12 | 13 | 13 |
| Monthly count mismatches | 0 | 0 | 0 |
| Cancellation rate | 7.00% | 6.89% | 6.89% |

The checks compare each month against the [reference counts](../dataset/expected_counts.json). A new January point should appear with 1,580 orders, and the 2025 counts should stay unchanged.

![After the update, the dashboard shows 18,725 orders and a new point for January 2026](images/incremental-test-after.png)

## 4. Refresh both tasks together

For a repeatable workflow, publish the imported dashboard in your workspace and create a Lakeflow Job with two tasks. Set `refresh_pipeline` to run the pipeline. Make `refresh_dashboard` depend on its success and target the published dashboard. Once configured, run this job in place of the two manual refreshes.

The original manual job run completed both tasks successfully.

![Successful Lakeflow job run with refresh_pipeline followed by refresh_dashboard](images/lakeflow-job-run.png)

## Troubleshooting

| Symptom | First check |
| --- | --- |
| 18,725 orders on the first run | Check whether January was included early or the volume already contained data. Reproduce the baseline in a fresh test location. |
| More orders than distinct IDs | Look for the same orders under different filenames. The v1 stream assumes a new file contains new orders. |
| Correct total with monthly mismatches | Compare the calendar months in `gold_monthly_orders` with the UTC timestamps and verify the pipeline time zone. |
| SQL passes but the dashboard is stale | Check the dashboard catalog, schema and warehouse, then refresh after the pipeline completes. |
