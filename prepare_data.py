"""Download the raw grocery data and shrink it to two small tables.

You only need this to rebuild the files in data/. The notebook reads the small files.
Source: Complete Journey study by 84.51, public domain (CC0)
https://github.com/bradleyboehmke/completejourney
"""
from pathlib import Path
from urllib.request import urlretrieve

import pandas as pd
import pyreadr

SOURCE = "https://raw.githubusercontent.com/bradleyboehmke/completejourney/master/data/"
raw = Path("data/raw")
raw.mkdir(parents=True, exist_ok=True)


def load(name):
    if not (raw / name).exists():
        urlretrieve(SOURCE + name, raw / name)
    return list(pyreadr.read_r(str(raw / name)).values())[0]


sales = load("transactions.rds").merge(load("products.rda"), on="product_id")
print(f"Purchases loaded: {len(sales):,}")

# Fuel is counted in tiny units, and MISCELLANEOUS is not a real product group
sales = sales[~sales["department"].isin(["FUEL", "MISCELLANEOUS", "COUPON"])]
sales = sales[sales["product_category"].notna()]

# Week 1 has one day of data and week 53 starts late, so both would look like a sales drop
sales = sales[sales["week"].between(2, 52)]
print(f"Purchases kept:   {len(sales):,}")

# Keep the 40 categories with the most sales
top = sales.groupby("product_category")["sales_value"].sum().nlargest(40).index
sales = sales[sales["product_category"].isin(top)]
print(f"In top 40 categories: {len(sales):,}")

totals = dict(units=("quantity", "sum"), sales=("sales_value", "sum"))

weekly = sales.groupby(["product_category", "week"], as_index=False).agg(**totals)
weekly.round(2).to_csv("data/weekly_category_sales.csv", index=False)

vendors = sales.groupby(["product_category", "manufacturer_id", "brand"], as_index=False).agg(**totals)
vendors.round(2).to_csv("data/vendor_category_sales.csv", index=False)
print("Category-weeks:", len(weekly), "| vendor rows:", len(vendors))
