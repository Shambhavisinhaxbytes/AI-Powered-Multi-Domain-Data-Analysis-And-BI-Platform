"""Simple rule-based fraud checks. A flag means "please check", not "fraud"."""
import pandas as pd

NEEDED = ["transaction_id", "sale_id", "customer_id", "payment_reference",
          "amount", "transaction_date", "transaction_status"]

HIGH_AMOUNT = 200000  # rupees


def find_fraud(file):
    # Only these columns are read, so test_scenario is never used
    data = pd.read_csv(file, usecols=lambda name: name in NEEDED)

    missing = [column for column in NEEDED if column not in data.columns]
    if missing:
        raise ValueError("Missing columns: " + ", ".join(missing))

    data["time"] = pd.to_datetime(data["transaction_date"])
    data = data.sort_values("time").reset_index(drop=True)
    has_reference = data["payment_reference"].notna()

    # Rule 1: a very large payment
    high = data["amount"] > HIGH_AMOUNT

    # Rule 2: the same payment recorded twice
    duplicate = has_reference & data.duplicated(
        subset=["sale_id", "payment_reference", "amount"], keep=False)

    # Rule 3: one payment reference used for different invoices
    sales_count = data.groupby("payment_reference")["sale_id"].transform("nunique")
    shared = sales_count > 1

    # Rule 4: one customer making 5 or more payments within one hour
    burst = pd.Series(False, index=data.index)
    for _, group in data.groupby("customer_id"):
        # set() so that a payment recorded twice is counted once
        for start in group["time"]:
            window = group[group["time"].between(start, start + pd.Timedelta("1h"))]
            if len(set(window["sale_id"])) >= 5:
                burst[window.index] = True

    # (which rows, points, reason)
    rules = [
        (high, 40, f"Amount is above INR {HIGH_AMOUNT:,}"),
        (duplicate, 50, "Same invoice, reference and amount recorded more than once"),
        (shared, 50, "Payment reference is used for different invoices"),
        (burst, 45, "Customer made 5 or more payments within one hour"),
        (burst & (data["time"].dt.hour < 5), 15, "Rapid payments between midnight and 5 AM"),
        (burst & (data["transaction_status"] == "Failed"), 10, "Failed attempt during rapid payments"),
    ]

    score = pd.Series(0, index=data.index)
    reasons = [[] for _ in range(len(data))]
    for matches, points, reason in rules:
        score[matches] += points
        for i in data.index[matches]:
            reasons[i].append(reason)

    data["risk_score"] = score.clip(upper=100)
    data["reasons"] = reasons
    data["risk_level"] = "Low"
    data.loc[data["risk_score"] >= 30, "risk_level"] = "Medium"
    data.loc[data["risk_score"] >= 70, "risk_level"] = "High"

    flagged = data[data["risk_score"] > 0].sort_values("risk_score", ascending=False)
    levels = data["risk_level"].value_counts()

    columns = ["transaction_id", "sale_id", "amount", "risk_score",
               "risk_level", "reasons"]
    return {
        "total_records": len(data),
        "flagged_records": len(flagged),
        "risk_levels": {name: int(levels.get(name, 0))
                        for name in ["Low", "Medium", "High"]},
        "note": "Flagged transactions need review. They are not confirmed fraud.",
        "top_suspicious": flagged[columns].head(20).to_dict(orient="records"),
    }
