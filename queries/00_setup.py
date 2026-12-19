import duckdb

path = "F:/SQL_Olist_project_db/archive/"

tables = {
    "orders": "olist_orders_dataset.csv",
    "payments": "olist_order_payments_dataset.csv",
    "items": "olist_order_items_dataset.csv",
    "products": "olist_products_dataset.csv",
    "customers": "olist_customers_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "reviews": "olist_order_reviews_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}

for table_name, file_name in tables.items():
    duckdb.sql(f"""
        CREATE OR REPLACE TABLE {table_name} AS
        SELECT * FROM '{path}{file_name}'
    """)

print("All tables loaded")
