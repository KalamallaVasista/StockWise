
-- ============================================================
-- STOCKWISE: INVENTORY & SUPPLY CHAIN INTELLIGENCE
-- Database: stockwise_db
-- Table: inventory_daily
-- Total analysis queries: 12
-- ============================================================

USE stockwise_db;


-- ============================================================
-- QUERY 1: OVERALL INVENTORY BUSINESS OVERVIEW
-- ============================================================

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT SKU_ID) AS total_skus,
    COUNT(DISTINCT Warehouse_ID) AS total_warehouses,
    COUNT(DISTINCT Supplier_ID) AS total_suppliers,
    COUNT(DISTINCT Region) AS total_regions,
    SUM(Units_Sold) AS total_units_sold,
    ROUND(AVG(Inventory_Level), 2) AS average_inventory_level,
    SUM(Below_Reorder_Point_Flag) AS replenishment_risk_records
FROM inventory_daily;


-- ============================================================
-- QUERY 2: WAREHOUSE PERFORMANCE COMPARISON
-- ============================================================

SELECT
    Warehouse_ID,
    ROUND(AVG(Inventory_Level), 2) AS average_inventory,
    ROUND(AVG(Inventory_Value), 2) AS average_daily_inventory_value,
    SUM(Units_Sold) AS total_units_sold,
    SUM(Below_Reorder_Point_Flag) AS replenishment_risk_records
FROM inventory_daily
GROUP BY Warehouse_ID
ORDER BY average_daily_inventory_value DESC;


-- ============================================================
-- QUERY 3: TOP 10 BEST-SELLING PRODUCTS
-- ============================================================

SELECT
    SKU_ID,
    SUM(Units_Sold) AS total_units_sold,
    ROUND(AVG(Units_Sold), 2) AS average_daily_sales,
    ROUND(AVG(Demand_Forecast), 2) AS average_daily_forecast,
    ROUND(AVG(Inventory_Level), 2) AS average_inventory
FROM inventory_daily
GROUP BY SKU_ID
ORDER BY total_units_sold DESC
LIMIT 10;


-- ============================================================
-- QUERY 4: TOP PRODUCTS WITH REPLENISHMENT RISK
-- ============================================================


SELECT
    SKU_ID,
    SUM(Below_Reorder_Point_Flag) AS replenishment_risk_records,
    ROUND(
        SUM(Below_Reorder_Point_Flag) * 100.0 / COUNT(*),
        2
    ) AS risk_percentage
FROM inventory_daily
GROUP BY SKU_ID
ORDER BY replenishment_risk_records DESC
LIMIT 10;


-- ============================================================
-- QUERY 5: SUPPLIER LEAD-TIME ANALYSIS
-- ============================================================

SELECT
    Supplier_ID,
    ROUND(AVG(Supplier_Lead_Time_Days), 2) AS average_lead_time_days,
    COUNT(DISTINCT SKU_ID) AS products_supplied,
    COUNT(DISTINCT Warehouse_ID) AS warehouses_served
FROM inventory_daily
GROUP BY Supplier_ID
ORDER BY average_lead_time_days DESC;


-- ============================================================
-- QUERY 6: MONTHLY SALES TREND
-- ============================================================

SELECT
    `Month`,
    Month_Name,
    SUM(Units_Sold) AS total_units_sold,
    ROUND(AVG(Units_Sold), 2) AS average_daily_sales
FROM inventory_daily
GROUP BY `Month`, Month_Name
ORDER BY `Month`;


-- ============================================================
-- QUERY 7: MONTHLY DEMAND FORECAST VARIANCE
-- Positive variance = Forecast higher than actual sales.
-- Negative variance = Forecast lower than actual sales.
-- ============================================================

SELECT
    `Month`,
    Month_Name,
    SUM(Units_Sold) AS actual_units_sold,
    ROUND(SUM(Demand_Forecast), 2) AS forecast_units,
    ROUND(
        SUM(Demand_Forecast) - SUM(Units_Sold),
        2
    ) AS forecast_variance,
    ROUND(
        (SUM(Demand_Forecast) - SUM(Units_Sold))
        * 100.0 / NULLIF(SUM(Units_Sold), 0),
        2
    ) AS variance_percentage
FROM inventory_daily
GROUP BY `Month`, Month_Name
ORDER BY `Month`;


-- ============================================================
-- QUERY 8: LOWEST SALES-VELOCITY PRODUCTS
-- Days of stock is an approximate inventory-to-sales proxy.
-- ============================================================

SELECT
    SKU_ID,
    SUM(Units_Sold) AS total_units_sold,
    ROUND(AVG(Units_Sold), 2) AS average_daily_sales,
    ROUND(AVG(Inventory_Level), 2) AS average_inventory,
    ROUND(
        AVG(Inventory_Level) / NULLIF(AVG(Units_Sold), 0),
        2
    ) AS estimated_days_of_stock
FROM inventory_daily
GROUP BY SKU_ID
ORDER BY average_daily_sales ASC
LIMIT 10;


-- ============================================================
-- QUERY 9: INVENTORY ANALYSIS BY WAREHOUSE AND REGION
-- Region is analysed as a recorded row-level attribute.
-- ============================================================

SELECT
    Warehouse_ID,
    Region,
    COUNT(DISTINCT SKU_ID) AS total_skus,
    ROUND(AVG(Inventory_Level), 2) AS average_inventory,
    ROUND(AVG(Inventory_Value), 2) AS average_daily_inventory_value,
    SUM(Units_Sold) AS total_units_sold,
    SUM(Below_Reorder_Point_Flag) AS replenishment_risk_records
FROM inventory_daily
GROUP BY Warehouse_ID, Region
ORDER BY Warehouse_ID, Region;


-- ============================================================
-- QUERY 10: SKU-LEVEL REPLENISHMENT RISK RANKING
-- ============================================================

SELECT
    SKU_ID,
    COUNT(*) AS replenishment_risk_records,
    ROUND(
        COUNT(*) * 100.0 / 365,
        2
    ) AS risk_percentage,
    SUM(Units_Sold) AS total_units_sold,
    ROUND(AVG(Inventory_Level), 2) AS average_inventory,
    ROUND(AVG(Reorder_Point), 2) AS average_reorder_point,
    ROUND(AVG(Supplier_Lead_Time_Days), 2) AS average_lead_time_days
FROM inventory_daily
WHERE Below_Reorder_Point_Flag = 1
GROUP BY SKU_ID
ORDER BY replenishment_risk_records DESC
LIMIT 10;


-- ============================================================
-- QUERY 11: CUMULATIVE REPLENISHMENT GAP BY SKU
-- This is a historical sum of daily threshold shortfalls,
-- NOT a current purchase order recommendation.
-- ============================================================

SELECT
    SKU_ID,
    COUNT(*) AS replenishment_risk_records,
    SUM(
        GREATEST(Reorder_Point - Inventory_Level, 0)
    ) AS cumulative_replenishment_gap
FROM inventory_daily
WHERE Below_Reorder_Point_Flag = 1
GROUP BY SKU_ID
ORDER BY cumulative_replenishment_gap DESC
LIMIT 10;


-- ============================================================
-- QUERY 12: ADVANCED WAREHOUSE RANKING
-- Uses CTE, aggregate functions and window functions.
-- Inventory value share is based on warehouse average
-- daily inventory values.
-- ============================================================

WITH warehouse_summary AS (
    SELECT
        Warehouse_ID,
        ROUND(AVG(Inventory_Value), 2) AS average_daily_inventory_value,
        ROUND(AVG(Inventory_Level), 2) AS average_inventory,
        SUM(Units_Sold) AS total_units_sold,
        SUM(Below_Reorder_Point_Flag) AS replenishment_risk_records
    FROM inventory_daily
    GROUP BY Warehouse_ID
),

warehouse_ranking AS (
    SELECT
        Warehouse_ID,
        average_daily_inventory_value,
        average_inventory,
        total_units_sold,
        replenishment_risk_records,

        RANK() OVER (
            ORDER BY average_daily_inventory_value DESC
        ) AS warehouse_rank,

        ROUND(
            average_daily_inventory_value * 100.0
            / SUM(average_daily_inventory_value) OVER (),
            2
        ) AS inventory_value_share_percentage

    FROM warehouse_summary
)

SELECT *
FROM warehouse_ranking
ORDER BY warehouse_rank;
