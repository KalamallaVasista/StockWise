
## Dashboard Screenshots

### Power BI Interactive Dashboard

![StockWise Power BI Dashboard](screenshots/StockWise_PowerBI_Dashboard.png)

### Excel Executive Dashboard

![StockWise Excel Dashboard](screenshots/StockWise_Excel_Dashboard.png)


# StockWise — Inventory & Supply Chain Intelligence

An end-to-end data analytics portfolio project focused on inventory monitoring, product sales analysis, warehouse performance and replenishment risk.

## Project Overview

StockWise analyses daily inventory and supply chain data to identify sales patterns, compare warehouse inventory, understand supplier lead times and highlight products that frequently fall below their reorder points.

The project demonstrates an end-to-end analytics workflow using Python, MySQL, SQL, Excel and Power BI.

## Business Objectives

- Analyse product sales performance.
- Compare inventory levels across warehouses.
- Identify products with replenishment risk.
- Examine supplier lead-time patterns.
- Monitor monthly sales trends.
- Present actionable business insights through an interactive dashboard.

## Technology Stack

| Tool | Purpose |
|---|---|
| Python | Data cleaning and preprocessing |
| Pandas | Data manipulation and validation |
| MySQL | Data storage |
| SQL | Business analysis and reporting |
| Microsoft Excel | PivotTables and executive dashboard |
| Power BI | Interactive dashboard and DAX |
| Git & GitHub | Version control and project publication |

## Dataset Overview

- Records: 91,250
- Columns: 20 after preprocessing
- SKUs: 50
- Warehouses: 5
- Suppliers: 10
- Regions: 4
- Reporting period: January 1 – December 30, 2024

**Data source:** [Supply Chain Operations & Inventory Analytics Dataset](https://github.com/Manipalsai/Supply-Chain-Operations-Inventory-Analytics)

This is a public portfolio dataset used for analytical simulation, not actual company operational data.

## Project Workflow

### 1. Python — Data Cleaning

- Inspected dataset structure and data quality.
- Checked missing values and duplicate records.
- Validated daily inventory records.
- Created additional analytical columns.
- Generated the cleaned dataset for downstream analysis.

### 2. MySQL — Data Loading

- Created the `stockwise_db` database.
- Created the `inventory_daily` table.
- Loaded 91,250 processed records.
- Verified the loaded record count.

### 3. SQL — Business Analysis

Performed analysis covering:

- Overall inventory overview.
- Warehouse performance comparison.
- Top-selling products.
- Replenishment risk by SKU.
- Supplier lead-time analysis.
- Monthly sales trends.
- Demand forecast variance.
- Inventory and warehouse comparisons.
- Advanced warehouse ranking using CTEs and window functions.

### 4. Excel — Executive Dashboard

Created an executive summary dashboard featuring:

- Key performance indicators.
- Monthly sales trend.
- Warehouse inventory comparison.
- Top-selling products.
- Replenishment risk analysis.
- Business insights.

### 5. Power BI — Interactive Dashboard

Developed a single-page interactive executive dashboard featuring:

- KPI cards.
- Monthly sales trend.
- Warehouse inventory value comparison.
- Top-selling products.
- Replenishment risk watchlist.
- Supplier lead-time analysis.
- Business insights.
- Interactive Date, Warehouse, Supplier, SKU and Region slicers.

Created DAX measures for the key performance indicators and validated the dashboard calculations against the SQL and Excel analysis.

## Key Business Findings

- Total units sold: 1,829,979.
- Average inventory level: 471.52.
- Total SKUs: 50.
- Total replenishment-risk observations: 4,787.
- SKU_18 recorded the highest sales with 37,234 units.
- WH_2 recorded the highest average daily inventory value at $6,651.99.
- SKU_14 had the highest replenishment-risk count with 105 observations.
- SUP_4 had the highest average recorded supplier lead time at 8.64 days.
- Monthly sales peaked in March and reached their lowest point in September.

## Data Interpretation Notes

- Replenishment-risk records represent daily observations below the reorder point, not unique products.
- Inventory value is analysed as a daily observation; its annual sum is not presented as a current inventory valuation.
- Recorded supplier lead time is not treated as actual delivery-delay performance.
- The dataset's Stockout_Flag contains only zero values and is not used as a stockout performance KPI.

## Project Structure

```text
StockWise/
│
├── data/
│   ├── raw/
│   └── processed/
│
├── python/
│   ├── 01_clean_data.py
│   └── 02_load_data_to_mysql.py
│
├── sql/
│   └── 01_inventory_analysis.sql
│
├── excel/
│   └── StockWise_Analysis.xlsx
│
├── powerbi/
│   └── StockWise_Dashboard.pbix
│
├── docs/
│
└── README.md
```

## Project Outcome

StockWise demonstrates practical data analytics skills across data preprocessing, relational database management, SQL-based business analysis, Excel reporting, DAX calculations and interactive Power BI dashboard development.