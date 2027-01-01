"""Totals, monthly and category summaries, and budget vs actual."""
import pandas as pd


def read(file, needed):
    data = pd.read_csv(file)
    missing = [column for column in needed if column not in data.columns]
    if missing:
        raise ValueError("Missing columns: " + ", ".join(missing))
    return data


def analyze(sales_file, expenses_file, budget_file):
    sales = read(sales_file, ["sale_date", "net_amount", "gross_profit", "order_status"])
    expenses = read(expenses_file, ["expense_date", "expense_category", "amount"])
    budget = read(budget_file, ["expense_category", "budget"])

    done = sales[sales["order_status"] == "Completed"]

    # Monthly summary: the first 7 characters of a date are year-month
    monthly = pd.DataFrame({
        "revenue": done.groupby(done["sale_date"].str[:7])["net_amount"].sum(),
        "gross_profit": done.groupby(done["sale_date"].str[:7])["gross_profit"].sum(),
        "expenses": expenses.groupby(expenses["expense_date"].str[:7])["amount"].sum(),
    }).fillna(0)
    monthly["net_profit"] = monthly["gross_profit"] - monthly["expenses"]
    monthly = monthly.round(2).rename_axis("month").reset_index()

    # Budget vs actual for each expense category
    actual = expenses.groupby("expense_category")["amount"].sum().rename("actual")
    compare = budget.set_index("expense_category").join(actual, how="outer").fillna(0)
    compare["variance"] = compare["actual"] - compare["budget"]
    compare["status"] = "Within budget"
    compare.loc[compare["variance"] > 0, "status"] = "Over budget"
    compare = compare.round(2).rename_axis("category").reset_index()

    revenue = done["net_amount"].sum()
    total_expenses = expenses["amount"].sum()

    return {
        "totals": {
            "completed_sales": len(done),
            "revenue": round(float(revenue), 2),
            "expenses": round(float(total_expenses), 2),
            "net_profit": round(float(done["gross_profit"].sum() - total_expenses), 2),
            "average_sale": round(float(done["net_amount"].mean()), 2),
        },
        "budget_vs_actual": compare.to_dict(orient="records"),
        "monthly_summary": monthly.to_dict(orient="records"),
    }
