# Data

The raw dataset is **not included** in this repository.

**Source:** Brazilian E-Commerce Public Dataset by Olist (Kaggle), published by Olist and André Sionek, 2018.
Search for "Brazilian E-Commerce Public Dataset by Olist" on Kaggle and use the dataset page for the
official download, citation and licence terms. The dataset is described there as released under
CC BY-NC-SA 4.0 - please confirm this on the Kaggle page before reusing the data.

**Files used (CSV):**

| File | Loaded into SQLite as |
|---|---|
| olist_orders_dataset.csv | `orders` |
| olist_customers_dataset.csv | `customers` |
| olist_order_items_dataset.csv | `order_items` |
| olist_order_reviews_dataset.csv | `order_reviews` |
| olist_order_payments_dataset.csv | `order_payments` |
| olist_products_dataset.csv | `products` |
| olist_sellers_dataset.csv | `sellers` |
| product_category_name_translation.csv | `category_translation` |

The geolocation file was not used.

**How to load (DB Browser for SQLite):** File > New Database (`olist.db`) > File > Import > Table from CSV file.
Tick "Column names in first line", comma separator, UTF-8, and rename each table as shown above.
