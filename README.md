# Parcel Pantry

Parcel Pantry is a Databricks project for tracking food delivery orders, sales, popular dishes, and cancellations. The project uses fictional order, customer, and restaurant data I created to test the pipeline and demonstrate the dashboard.

## Dashboard Preview

The Orders & Sales page shows total orders, placed and delivered order value, and the cancellation rate. It also shows how order volume changes month to month and how orders break down by status.

![Parcel Pantry dashboard showing 6,603 orders, monthly order trends, and orders by status](docs/images/dashboard-overview.png)

## Architecture

- **Bronze:** Ingests monthly order JSON files and reference CSVs.
- **Silver:** Cleans the records and separates orders from their line items.
- **Gold:** Builds reporting views for the dashboard’s three pages: Orders & Sales, Customers & Delivery Areas, and Restaurants & Delivery Agents.

### Incremental pipeline test

With 12 monthly files loaded, the dashboard showed **5,963 orders**. I added a 13th file containing **640 January 2026 orders** and ran a normal pipeline update, without a full refresh. The dashboard total rose to **6,603**, January 2026 appeared in the monthly chart, and the previous months stayed unchanged.

**Before: 5,963 orders across 12 months**

![Dashboard before the incremental update: 5,963 orders from January to December 2025](docs/images/incremental-test-before.png)

**After: 6,603 orders, including 640 in January 2026**

![Dashboard after the incremental update: 6,603 orders, with January 2026 added](docs/images/incremental-test-after.png)

Running the pipeline again without adding a new file kept the total at **6,603**.

### Workflow orchestration

A Lakeflow Job refreshes the pipeline first, then refreshes the published dashboard. The manual test run completed successfully for both tasks.

![Successful Lakeflow job run: pipeline refresh followed by dashboard refresh](docs/images/lakeflow-job-run.png)