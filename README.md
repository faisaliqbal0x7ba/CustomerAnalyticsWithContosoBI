# CustomerAnalyticsWithContosoBI
This repository details a popular analytics technique to analyze customer behaviour on month to date basis. There are several consideration about this analysis. One is the optimization at the database level where as the other is generating valuable insights at dashboard level. This repository details them both
Markdown
# Daily MTD Customer & Revenue Analytics (Jan 2023 – Dec 2025)

An end-to-end analytics solution combining **SQL Server** single-pass aggregations with a **Power BI** split-grain semantic model to deliver fast Month-to-Date (MTD) comparative insights across **Customer Counts**, **Net Revenue**, and **Gross Profit Margin %**.

---

## Architecture Overview

Rather than scanning large fact tables repeatedly at query or report time or pushing heavy row-by-row iterators into DAX, this architecture shifts heavy historical and running aggregations into SQL Server and exposes a lean, model-ready output table to Power BI.

* **Source & Staging:** Single-pass T-SQL pipeline staging daily customer sales history in `#DailyCustomerSalesHistory` with a **Clustered Columnstore Index (CCI)**.
* **Analytical Mart:** Materialized output table `[dbo].[Daily_MTD_Running_Customer_Analysis_2023_2025]` populated via `WITH (TABLOCK)` for minimal logging and fast bulk load.
* **Semantic & Visual Layer:** Power BI split-grain model supporting 2025 month selection and multi-select period comparisons (*Selected Month*, *Previous Month*, *Same Period Last Year*).

---

## Database Size & Storage Design

> *Tip: Replace the bracketed figures below with your actual `sp_spaceused` / `sys.dm_db_partition_stats` metrics once your scripts are finalized.*

* **Avoided Multi-Scan Fact Overhead:** Replaces repeated passes over granular transaction/fact tables and avoids reliance on `[Customer Monthly Stats]` for daily running MTD curves.
* **Columnar Compression (CCI):** Staging `#DailyCustomerSalesHistory` with a Clustered Columnstore Index compresses repetitive customer/date/metric columns and speeds up analytical scans.
* **Minimized Log & Footprint Growth:** Uses `WITH (TABLOCK)` when loading `[dbo].[Daily_MTD_Running_Customer_Analysis_2023_2025]` and keeps only the required daily MTD analytical grain for `2023-01-01` through `2025-12-31`.
* **Storage Footprint Summary:**
  * **Raw / Source Fact Table Size:** `[e.g., XX GB / XXXM rows]`
  * **Staged `#DailyCustomerSalesHistory` (CCI):** `[e.g., X.X GB]`
  * **`[dbo].[Daily_MTD_Running_Customer_Analysis_2023_2025]`:** `[e.g., XXX MB / X.XM rows]`
  * **Estimated Size / I/O Reduction:** `[e.g., ~XX% smaller than raw scan footprint]`

---

## SQL Server Aggregation Pipeline

The T-SQL script processes the `Jan 2023 – Dec 2025` window in a single pass to compute both cohort/lifecycle context and daily MTD running metrics without expensive Cartesian joins:

1. **Single-Pass Staging (`#DailyCustomerSalesHistory`):** Captures daily customer-level sales, net revenue, and gross profit metrics in one pass, indexed with a Clustered Columnstore Index.
2. **Lifecycle & Prior-Period Context (`MIN` & `LAG`):** Computes historical first-seen/lifetime monthly markers (`MIN`) and prior-period comparisons (`LAG`) cleanly over ordered partitions.
3. **Daily MTD Running Metrics:** Calculates cumulative MTD customer counts, net revenue, gross profit, and gross profit margin % by day of month, writing out to `[dbo].[Daily_MTD_Running_Customer_Analysis_2023_2025]` with `WITH (TABLOCK)`.

### Key SQL Queries

```sql
-- [Paste or upload your SQL script sections here:
--  1. #DailyCustomerSalesHistory creation + Clustered Columnstore Index
--  2. Window aggregations (MIN / LAG / running MTD calculations)
--  3. Final INSERT INTO [dbo].[Daily_MTD_Running_Customer_Analysis_2023_2025] WITH (TABL
