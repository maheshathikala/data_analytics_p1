import os
import pandas as pd
from urllib.parse import quote_plus
from sqlalchemy import create_engine

folder = r"C:\Users\mahes\Desktop\data_analytics_p1\data"
user = input("MySQL username (root or maahi): ")
password = quote_plus(input("MySQL password: "))
engine = create_engine(f"mysql+pymysql://{user}:{password}@127.0.0.1:3306/olist")

for file in sorted(os.listdir(folder)):
    if not file.endswith(".csv"):
        continue
    table = file.replace("olist_", "").replace("_dataset.csv", "").replace(".csv", "")
    header = pd.read_csv(os.path.join(folder, file), nrows=0).columns
    zip_cols = {c: str for c in header if "zip_code_prefix" in c}
    df = pd.read_csv(os.path.join(folder, file), dtype=zip_cols)
    df.to_sql(table, engine, if_exists="replace", index=False, chunksize=10000)
    print(f"{table}: {len(df)} rows loaded")