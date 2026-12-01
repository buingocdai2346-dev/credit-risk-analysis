import pandas as pd
from pathlib import Path

RAW = Path(r"D:\credit-risk-analysis\data\raw")
OUT = Path(r"D:\credit-risk-analysis\sql\02_load_staging.sql")
files = ["application_train", "bureau", "previous_application"]

parts = ["USE CreditRisk;\nGO\n"]
for name in files:
    cols = pd.read_csv(RAW / f"{name}.csv", nrows=0).columns
    col_sql = ",\n    ".join(f"[{c}] VARCHAR(255) NULL" for c in cols)
    parts.append(f"""
IF OBJECT_ID('stg.{name}') IS NOT NULL DROP TABLE stg.{name};
GO
CREATE TABLE stg.{name} (
    {col_sql}
);
GO
BULK INSERT stg.{name}
FROM '{RAW / (name + ".csv")}'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    ROWTERMINATOR = '0x0a',
    CODEPAGE = '65001',
    TABLOCK
);
GO
SELECT '{name}' AS table_name, COUNT(*) AS n_rows FROM stg.{name};
GO
""")

OUT.write_text("\n".join(parts), encoding="utf-8")
print("Đã tạo", OUT)
for name in files:
    n = len(pd.read_csv(RAW / f"{name}.csv", usecols=[0]))
    print(name, "→", n, "dòng trong CSV")