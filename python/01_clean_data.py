
import pandas as pd
from pathlib import Path

# --------------------------------------------------
# 1. Define project paths
# --------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent

RAW_FILE = PROJECT_ROOT / "data" / "raw" / "supply_chain_dataset1.csv"
OUTPUT_FILE = PROJECT_ROOT / "data" / "processed" / "stockwise_cleaned.csv"

# --------------------------------------------------
# 2. Load raw dataset
# --------------------------------------------------

print("Loading StockWise dataset...")

df = pd.read_csv(RAW_FILE)

print(f"Original records: {len(df):,}")
print(f"Original columns: {len(df.columns)}")

# --------------------------------------------------
# 3. Standardize column names and text fields
# --------------------------------------------------

df.columns = df.columns.str.strip()

text_columns = [
    "SKU_ID",
    "Warehouse_ID",
    "Supplier_ID",
    "Region"
]

for column in text_columns:
    df[column] = df[column].astype("string").str.strip()

# --------------------------------------------------
# 4. Convert date column
# --------------------------------------------------

df["Date"] = pd.to_datetime(
    df["Date"],
    format="%d-%m-%Y",
    errors="coerce"
)

# --------------------------------------------------
# 5. Validate missing values and duplicates
# --------------------------------------------------

missing_values = df.isnull().sum().sum()

duplicate_rows = df.duplicated().sum()

duplicate_keys = df.duplicated(
    subset=["Date", "SKU_ID", "Warehouse_ID"]
).sum()

print("\nDATA QUALITY CHECKS")
print("-------------------")
print(f"Missing values: {missing_values}")
print(f"Duplicate rows: {duplicate_rows}")
print(f"Duplicate daily keys: {duplicate_keys}")

if missing_values > 0:
    raise ValueError("Missing values detected. Review before proceeding.")

if duplicate_rows > 0 or duplicate_keys > 0:
    raise ValueError("Duplicate records detected. Review before proceeding.")

# --------------------------------------------------
# 6. Validate numerical fields
# --------------------------------------------------

numeric_columns = [
    "Units_Sold",
    "Inventory_Level",
    "Supplier_Lead_Time_Days",
    "Reorder_Point",
    "Order_Quantity",
    "Unit_Cost",
    "Unit_Price",
    "Promotion_Flag",
    "Stockout_Flag",
    "Demand_Forecast"
]

for column in numeric_columns:
    df[column] = pd.to_numeric(
        df[column],
        errors="coerce"
    )

if df[numeric_columns].isnull().any().any():
    raise ValueError("Invalid numerical values detected.")

if (df[["Units_Sold", "Inventory_Level", "Supplier_Lead_Time_Days",
        "Reorder_Point", "Order_Quantity", "Unit_Cost",
        "Unit_Price", "Demand_Forecast"]] < 0).any().any():
    raise ValueError("Negative values detected in non-negative fields.")

# --------------------------------------------------
# 7. Validate date range and business flags
# --------------------------------------------------

if df["Date"].isnull().any():
    raise ValueError("Invalid dates detected.")

if not df["Promotion_Flag"].isin([0, 1]).all():
    raise ValueError("Unexpected Promotion_Flag values.")

if not df["Stockout_Flag"].isin([0, 1]).all():
    raise ValueError("Unexpected Stockout_Flag values.")

# --------------------------------------------------
# 8. Create analytical columns
# --------------------------------------------------

df["Inventory_Value"] = (
    df["Inventory_Level"] * df["Unit_Cost"]
)

df["Below_Reorder_Point_Flag"] = (
    df["Inventory_Level"] < df["Reorder_Point"]
).astype("int64")

df["Year"] = df["Date"].dt.year
df["Month"] = df["Date"].dt.month
df["Month_Name"] = df["Date"].dt.strftime("%B")

# --------------------------------------------------
# 9. Sort records
# --------------------------------------------------

df = df.sort_values(
    by=["Date", "SKU_ID", "Warehouse_ID"]
).reset_index(drop=True)

# --------------------------------------------------
# 10. Save processed dataset
# --------------------------------------------------

OUTPUT_FILE.parent.mkdir(
    parents=True,
    exist_ok=True
)

df.to_csv(OUTPUT_FILE, index=False)

# --------------------------------------------------
# 11. Print final report
# --------------------------------------------------

print("\nCLEANING COMPLETED")
print("------------------")
print(f"Final records: {len(df):,}")
print(f"Final columns: {len(df.columns)}")
print(f"Date range: {df['Date'].min().date()} to {df['Date'].max().date()}")
print(f"Below reorder point: {df['Below_Reorder_Point_Flag'].sum():,}")
print(f"Stockout flag values: {df['Stockout_Flag'].unique().tolist()}")
print(f"Total inventory value: ${df['Inventory_Value'].sum():,.2f}")

print(f"\nProcessed file saved at:\n{OUTPUT_FILE}")
