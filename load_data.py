from getpass import getpass
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine, URL

url = URL.create("postgresql+psycopg2", username="postgres",
                 password=getpass("PostgreSQL password: "),
                 host="localhost", port=5432, database="olist")
engine = create_engine(url)

for file in Path("data").glob("*.csv"):
    table = file.stem.replace("olist_", "").replace("_dataset", "")
    df = pd.read_csv(file)
    for col in df.columns:
        if col.endswith(("_date", "_timestamp", "_at")):
            df[col] = pd.to_datetime(df[col])

    df.to_sql(table, engine, if_exists="replace", index=False)
    print(table, df.shape)

print("All done!")