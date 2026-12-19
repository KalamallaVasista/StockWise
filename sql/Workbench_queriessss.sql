-- 1. Overall inventory overview

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT SKU_ID) AS total_skus,
    COUNT(DISTINCT Warehouse_ID) AS total_warehouses,
    COUNT(DISTINCT Supplier_ID) AS total_suppliers,
    COUNT(DISTINCT Region) AS total_regions,
    SUM(Units_Sold) AS total_units_sold,
    AVG(Inventory_Level) AS average_inventory_level,
    SUM(Below_Reorder_Point_Flag) AS replenishment_risk_records
FROM inventory_daily;


-- 2. Inventory value by warehouse

SELECT
    Warehouse_ID,
    COUNT(DISTINCT SKU_ID) AS total_skus,
    ROUND(AVG(Inventory_Level), 2) AS average_stock,
    ROUND(SUM(Inventory_Value) / COUNT(*), 2)
        AS average_daily_inventory_value,
    SUM(Below_Reorder_Point_Flag) AS replenishment_risk_records
FROM inventory_daily
GROUP BY Warehouse_ID
ORDER BY average_daily_inventory_value DESC;


-- 3. Top 10 products by total units sold

SELECT
    SKU_ID,
    SUM(Units_Sold) AS total_units_sold,
    ROUND(AVG(Units_Sold), 2) AS average_daily_units_sold,
    ROUND(AVG(Demand_Forecast), 2) AS average_daily_forecast,
    ROUND(AVG(Inventory_Level), 2) AS average_inventory
FROM inventory_daily
GROUP BY SKU_ID
ORDER BY total_units_sold DESC
LIMIT 10;


-- 4. Replenishment risk by product

SELECT
    SKU_ID,
    COUNT(*) AS total_daily_records,
    SUM(Below_Reorder_Point_Flag) AS risk_records,
    ROUND(
        SUM(Below_Reorder_Point_Flag) * 100.0 / COUNT(*),
        2
    ) AS risk_percentage,
    ROUND(AVG(Inventory_Level), 2) AS average_inventory,
    ROUND(AVG(Reorder_Point), 2) AS average_reorder_point
FROM inventory_daily
GROUP BY SKU_ID
ORDER BY risk_percentage DESC
LIMIT 10;

-- 5. Supplier lead-time analysis

SELECT
    Supplier_ID,
    COUNT(DISTINCT SKU_ID) AS products_supplied,
    COUNT(DISTINCT Warehouse_ID) AS warehouses_served,
    ROUND(AVG(Supplier_Lead_Time_Days), 2) AS average_lead_time,
    MIN(Supplier_Lead_Time_Days) AS minimum_lead_time,
    MAX(Supplier_Lead_Time_Days) AS maximum_lead_time
FROM inventory_daily
GROUP BY Supplier_ID
ORDER BY average_lead_time DESC;


-- 6. Monthly sales trend

SELECT
    `Year`,
    `Month`,
    Month_Name,
    SUM(Units_Sold) AS total_units_sold,
    ROUND(AVG(Units_Sold), 2) AS average_daily_units_sold,
    ROUND(SUM(Demand_Forecast), 2) AS total_forecast_demand
FROM inventory_daily
GROUP BY
    `Year`,
    `Month`,
    Month_Name
ORDER BY
    `Year`,
    `Month`;
    
    
-- 7. Monthly demand forecast variance

SELECT
    `Year`,
    `Month`,
    Month_Name,

    SUM(Units_Sold) AS actual_sales,

    ROUND(SUM(Demand_Forecast), 2) AS forecast_demand,

    ROUND(
        SUM(Demand_Forecast) - SUM(Units_Sold),
        2
    ) AS forecast_variance,

    ROUND(
        (
            SUM(Demand_Forecast) - SUM(Units_Sold)
        ) * 100.0 / NULLIF(SUM(Units_Sold), 0),
        2
    ) AS variance_percentage

FROM inventory_daily

GROUP BY
    `Year`,
    `Month`,
    Month_Name

ORDER BY
    `Year`,
    `Month`;
    
    
-- 8. Slow-moving product analysis

SELECT
    SKU_ID,

    SUM(Units_Sold) AS total_units_sold,

    ROUND(AVG(Units_Sold), 2) AS average_daily_sales,

    ROUND(AVG(Inventory_Level), 2) AS average_inventory,

    ROUND(
        AVG(Inventory_Level) /
        NULLIF(AVG(Units_Sold), 0),
        2
    ) AS estimated_days_of_stock

FROM inventory_daily

GROUP BY SKU_ID

HAVING AVG(Units_Sold) > 0

ORDER BY average_daily_sales ASC

LIMIT 10;

-- 9. Inventory position by warehouse and region

SELECT
    Warehouse_ID,
    Region,
    COUNT(DISTINCT SKU_ID) AS total_products,
    ROUND(AVG(Inventory_Level), 2) AS average_inventory,
    ROUND(AVG(Inventory_Value), 2) AS average_daily_inventory_value,
    SUM(Units_Sold) AS total_units_sold,
    SUM(Below_Reorder_Point_Flag) AS replenishment_risk_records

FROM inventory_daily

GROUP BY
    Warehouse_ID,
    Region

ORDER BY
    Warehouse_ID,
    average_daily_inventory_value DESC;


-- 10. SKU-level inventory risk ranking

SELECT
    SKU_ID,

    SUM(Below_Reorder_Point_Flag) AS risk_records,

    ROUND(
        SUM(Below_Reorder_Point_Flag) * 100.0 / COUNT(*),
        2
    ) AS risk_percentage,

    SUM(Units_Sold) AS total_units_sold,

    ROUND(AVG(Inventory_Level), 2) AS average_inventory,

    ROUND(AVG(Reorder_Point), 2) AS average_reorder_point,

    ROUND(
        AVG(Supplier_Lead_Time_Days),
        2
    ) AS average_supplier_lead_time

FROM inventory_daily

GROUP BY SKU_ID

ORDER BY
    risk_records DESC,
    total_units_sold DESC

LIMIT 10;


-- 11. Reorder quantity analysis

SELECT
    SKU_ID,

    COUNT(*) AS total_records,

    SUM(
        CASE
            WHEN Inventory_Level < Reorder_Point
            THEN 1
            ELSE 0
        END
    ) AS replenishment_risk_records,

    SUM(
        CASE
            WHEN Inventory_Level < Reorder_Point
            THEN Reorder_Point - Inventory_Level
            ELSE 0
        END
    ) AS estimated_replenishment_gap,

    ROUND(
        AVG(Inventory_Level),
        2
    ) AS average_inventory

FROM inventory_daily

GROUP BY SKU_ID

ORDER BY estimated_replenishment_gap DESC

LIMIT 10;


-- 12. Advanced warehouse ranking using CTE and window functions

WITH warehouse_summary AS (

    SELECT
        Warehouse_ID,

        ROUND(
            AVG(Inventory_Value),
            2
        ) AS average_daily_inventory_value,

        ROUND(
            AVG(Inventory_Level),
            2
        ) AS average_inventory,

        SUM(Units_Sold) AS total_units_sold,

        SUM(Below_Reorder_Point_Flag) AS risk_records

    FROM inventory_daily

    GROUP BY Warehouse_ID
),

warehouse_ranking AS (

    SELECT
        Warehouse_ID,
        average_daily_inventory_value,
        average_inventory,
        total_units_sold,
        risk_records,

        DENSE_RANK() OVER (
            ORDER BY average_daily_inventory_value DESC
        ) AS warehouse_rank,

        ROUND(
            average_daily_inventory_value * 100.0 /
            SUM(average_daily_inventory_value) OVER (),
            2
        ) AS inventory_value_share_percentage

    FROM warehouse_summary
)

SELECT *
FROM warehouse_ranking
ORDER BY warehouse_rank;

