"""Reads the CSV files and turns them into short business insights."""
from pathlib import Path

import pandas as pd

DATA_DIR = (Path(__file__).resolve().parent.parent
            / "Business_domain_project" / "Business_Dataset")


def money(value):
    sign = "-" if value < 0 else ""
    return f"{sign}INR {abs(value):,.2f}"


def load(name, columns):
    # Read only the columns we need. test_scenario is never loaded.
    return pd.read_csv(DATA_DIR / name, usecols=columns)


def get_insights():
    sales = load("sales.csv", ["product_id", "sale_date", "net_amount",
                               "gross_profit", "order_status"])
    products = load("products.csv", ["product_id", "category"])
    expenses = load("expenses.csv", ["expense_category", "amount"])
    payments = load("transactions.csv", ["sale_id", "payment_reference", "amount"])

    done = sales[sales["order_status"] == "Completed"]
    revenue = done["net_amount"].sum()
    total_expenses = expenses["amount"].sum()
    net_profit = done["gross_profit"].sum() - total_expenses

    by_category = (done.merge(products, on="product_id")
                   .groupby("category")["net_amount"].sum())
    by_month = done.groupby(done["sale_date"].str[:7])["net_amount"].sum()
    by_expense = expenses.groupby("expense_category")["amount"].sum()
    returned = (sales["order_status"] == "Returned").mean() * 100

    # Rows without a reference (Cash on Delivery) cannot be compared
    referenced = payments.dropna(subset=["payment_reference"])
    duplicates = referenced.duplicated(
        subset=["sale_id", "payment_reference", "amount"]).sum()
    sales_per_reference = referenced.groupby("payment_reference")["sale_id"].nunique()
    shared = (sales_per_reference > 1).sum()

    return [
        f"Total revenue from {len(done):,} completed orders is {money(revenue)}.",
        f"Total expenses are {money(total_expenses)}.",
        f"Net profit is {money(net_profit)}.",
        f"Top product category is {by_category.idxmax()} with {money(by_category.max())}.",
        f"Best sales month is {by_month.idxmax()} with {money(by_month.max())}.",
        f"Largest expense category is {by_expense.idxmax()} at {money(by_expense.max())}.",
        f"{returned:.1f}% of all orders were returned.",
        f"{duplicates} payment records look like duplicates and need review.",
        f"{shared} payment references are used for more than one sale and need review.",
    ]
