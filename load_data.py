import hashlib
import pandas as pd
import uuid
from sqlalchemy import create_engine
from config import CONNECTION_STRING, SCHEMA
from datetime import datetime

CSV_PATH = "data/sales.csv"
LOAD_SOURCE = "sales_csv"
LOAD_DATE = datetime.now()

engine = create_engine(CONNECTION_STRING)

df = pd.read_csv(CSV_PATH)

def hash_key(value: str):
    return hashlib.md5(value.encode("utf-8")).hexdigest()

df["H_Hash_Customer"] = df.apply(
    lambda x: hash_key(f"{x['Segment']}_{x['Country']}_{x['City']}_{x['Postal Code']}"),
    axis=1,
)
df["Customer_ID"] = [uuid.uuid4() for _ in range(len(df))]

df["H_Hash_Product"] = df.apply(
    lambda x: hash_key(f"{x['Category']}_{x['Sub-Category']}"),
    axis=1,
)
df["Product_ID"] = [uuid.uuid4() for _ in range(len(df))]

df["H_Hash_Shipment"] = df["Ship Mode"].apply(hash_key)
df["Shipment_ID"] = [uuid.uuid4() for _ in range(len(df))]

df["H_Hash_Sale"] = [hash_key(f"{uuid.uuid4()}_{i}") for i in range(len(df))]
df["Sale_ID"] = [uuid.uuid4() for _ in range(len(df))]

df["L_Sale_Customer_HK"] = df.apply(lambda x: hash_key(x["H_Hash_Sale"] + x["H_Hash_Customer"]), axis=1)
df["L_Sale_Product_HK"] = df.apply(lambda x: hash_key(x["H_Hash_Sale"] + x["H_Hash_Product"]), axis=1)
df["L_Sale_Shipment_HK"] = df.apply(lambda x: hash_key(x["H_Hash_Sale"] + x["H_Hash_Shipment"]), axis=1)

with engine.begin() as conn:
    df_h_customer = df[["H_Hash_Customer", "Customer_ID"]].drop_duplicates()
    df_h_customer["H_Load_Source"] = LOAD_SOURCE
    df_h_customer["H_Load_Date"] = LOAD_DATE
    df_h_customer.to_sql("H_CUSTOMER", conn, schema=SCHEMA, if_exists="append", index=False)

    df_h_product = df[["H_Hash_Product", "Product_ID"]].drop_duplicates()
    df_h_product["H_Load_Source"] = LOAD_SOURCE
    df_h_product["H_Load_Date"] = LOAD_DATE
    df_h_product.to_sql("H_PRODUCT", conn, schema=SCHEMA, if_exists="append", index=False)

    df_h_shipment = df[["H_Hash_Shipment", "Shipment_ID"]].drop_duplicates()
    df_h_shipment["H_Load_Source"] = LOAD_SOURCE
    df_h_shipment["H_Load_Date"] = LOAD_DATE
    df_h_shipment.to_sql("H_SHIPMENT", conn, schema=SCHEMA, if_exists="append", index=False)

    df_h_sales = df[["H_Hash_Sale", "Sale_ID"]].drop_duplicates()
    df_h_sales["H_Load_Source"] = LOAD_SOURCE
    df_h_sales["H_Load_Date"] = LOAD_DATE
    df_h_sales.to_sql("H_SALES", conn, schema=SCHEMA, if_exists="append", index=False)

    df_link_sale_customer = df[["L_Sale_Customer_HK", "H_Hash_Sale", "H_Hash_Customer"]].drop_duplicates()
    df_link_sale_customer["H_Load_Source"] = LOAD_SOURCE
    df_link_sale_customer["H_Load_Date"] = LOAD_DATE
    df_link_sale_customer.to_sql("LINK_SALE_CUSTOMER", conn, schema=SCHEMA, if_exists="append", index=False)

    df_link_sale_product = df[["L_Sale_Product_HK", "H_Hash_Sale", "H_Hash_Product"]].drop_duplicates()
    df_link_sale_product["H_Load_Source"] = LOAD_SOURCE
    df_link_sale_product["H_Load_Date"] = LOAD_DATE
    df_link_sale_product.to_sql("LINK_SALE_PRODUCT", conn, schema=SCHEMA, if_exists="append", index=False)

    df_link_sale_shipment = df[["L_Sale_Shipment_HK", "H_Hash_Sale", "H_Hash_Shipment"]].drop_duplicates()
    df_link_sale_shipment["H_Load_Source"] = LOAD_SOURCE
    df_link_sale_shipment["H_Load_Date"] = LOAD_DATE
    df_link_sale_shipment.to_sql("LINK_SALE_SHIPMENT", conn, schema=SCHEMA, if_exists="append", index=False)

    df_s_customer = df[["H_Hash_Customer", "Segment", "Country", "City", "State", "Postal Code", "Region"]].copy()
    df_s_customer["Load_Date"] = LOAD_DATE
    df_s_customer["Hash_Diff"] = df_s_customer.apply(lambda x: hash_key("_".join(x.astype(str))), axis=1)
    df_s_customer["Load_Source"] = LOAD_SOURCE
    df_s_customer.to_sql("S_CUSTOMER_DETAILS", conn, schema=SCHEMA, if_exists="append", index=False)

    df_s_product = df[["H_Hash_Product", "Category", "Sub-Category"]].copy()
    df_s_product["Load_Date"] = LOAD_DATE
    df_s_product["Hash_Diff"] = df_s_product.apply(lambda x: hash_key("_".join(x.astype(str))), axis=1)
    df_s_product["Load_Source"] = LOAD_SOURCE
    df_s_product.to_sql("S_PRODUCT_DETAILS", conn, schema=SCHEMA, if_exists="append", index=False)

    df_s_shipment = df[["H_Hash_Shipment", "Ship Mode"]].copy()
    df_s_shipment["Load_Date"] = LOAD_DATE
    df_s_shipment["Hash_Diff"] = df_s_shipment["Ship Mode"].apply(hash_key)
    df_s_shipment["Load_Source"] = LOAD_SOURCE
    df_s_shipment.to_sql("S_SHIPMENT_DETAILS", conn, schema=SCHEMA, if_exists="append", index=False)

    df_s_sales = df[["H_Hash_Sale", "Sales", "Quantity", "Discount", "Profit"]].copy()
    df_s_sales["Load_Date"] = LOAD_DATE
    df_s_sales["Hash_Diff"] = df_s_sales.apply(lambda x: hash_key("_".join(x.astype(str))), axis=1)
    df_s_sales["Load_Source"] = LOAD_SOURCE
    df_s_sales.to_sql("S_SALE_METRICS", conn, schema=SCHEMA, if_exists="append", index=False)

print("✅ Данные успешно загружены")