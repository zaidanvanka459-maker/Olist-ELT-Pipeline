import os
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

## 1.  Connecting to the Database
load_dotenv()
connection_url = URL.create(
    "mysql+pymysql",
    username=os.getenv("DB_USER"),
    password=os.getenv("DB_PASSWORD"),
    host=os.getenv("DB_HOST"),
    port=int(os.getenv("DB_PORT")),
    database=os.getenv("DB_NAME")
)

## 2. Finding the Database
CSV_Folder = r"D:\olist-elt-pipeline\raw"

## 3. Changing the name of the table so its easier to read
file_table = {
    "olist_customers_dataset.csv": "customers",
    "olist_geolocation_dataset.csv": "geolocation",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "order_payments",
    "olist_order_reviews_dataset.csv": "order_reviews",
    "olist_orders_dataset.csv": "orders",
    "olist_products_dataset.csv": "products",
    "olist_sellers_dataset.csv": "sellers",
    "product_category_name_translation.csv": "product_category_name_translation"
}

## 4. Create Engine
engine = create_engine(connection_url)

## 5. Create a Function to read the CSV File and load it into the database

for csv_file, table_name in file_table.items():
    file_path = os.path.join(CSV_Folder, csv_file)
    if not os.path.exists(file_path):
        print(f"File {csv_file} does not exist in the specified folder.")
        continue

    print("Loading...")
    df = pd.read_csv(file_path)

    ## 6. Loading it into the database

    df.to_sql(
        name= table_name,
        con= engine,
        if_exists= "replace",
        index= False,
        chunksize= 5000
    )
    print(f"Done: {len(df)} records loaded into the table {table_name}")


print("All CSV files have been loaded into the database successfully.")

