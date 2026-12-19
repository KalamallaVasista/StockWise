
import os
import pandas as pd
from pathlib import Path
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

# --------------------------------------------------
# 1. Project paths
# --------------------------------------------------

PROJECT_ROOT = Path(__file__).resolve().parent.parent
INPUT_FILE = PROJECT_ROOT / "data" / "processed" / "stockwise_cleaned.csv"

# --------------------------------------------------
# 2. MySQL connection details
# --------------------------------------------------

username = "root"
password = os.getenv("STOCKWISE_DB_PASSWORD")

if not password:
    raise ValueError(
        "MySQL password not found. "
        "Set the STOCKWISE_DB_PASSWORD environment variable."
    )

host = "localhost"
port = 3306
database = "stockwise_db"

connection_url = URL.create(
    drivername="mysql+pymysql",
    username=username,
    password=password,
    host=host,
    port=port,
    database=database
)

engine = create_engine(connection_url)

# --------------------------------------------------
# 3. Load cleaned CSV
# --------------------------------------------------

print("Loading cleaned StockWise dataset...")

df = pd.read_csv(INPUT_FILE, parse_dates=["Date"])

print(f"Records found: {len(df):,}")

# --------------------------------------------------
# 4. Load data into MySQL
# --------------------------------------------------

print("\nLoading records into MySQL...")

df.to_sql(
    name="inventory_daily",
    con=engine,
    if_exists="append",
    index=False,
    chunksize=5000,
    method="multi"
)

# --------------------------------------------------
# 5. Verify loaded records
# --------------------------------------------------

with engine.connect() as connection:
    result = connection.execute(
        text("SELECT COUNT(*) FROM inventory_daily")
    )
    count = result.scalar()

print("\nDATA LOADING COMPLETED")
print("----------------------")
print(f"Records in table: {count:,}")

engine.dispose()
