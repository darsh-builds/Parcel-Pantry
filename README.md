# Parcel-Pantry
A databricks pipeline for tracking restaurant sales, popular menu items, and cancellations.

### Workflow orchestration

A Lakeflow Job refreshes the pipeline first, then refreshes the published dashboard. The manual test run completed successfully for both tasks.

![Successful Lakeflow job run: pipeline refresh followed by dashboard refresh](docs/images/lakeflow-job-run.png)