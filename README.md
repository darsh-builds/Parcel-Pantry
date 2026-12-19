# Parcel-Pantry
A databricks pipeline for tracking restaurant sales, popular menu items, and cancellations.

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