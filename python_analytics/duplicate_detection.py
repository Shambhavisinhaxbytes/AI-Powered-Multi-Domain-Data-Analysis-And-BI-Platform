"""Finds payment records that were entered more than once."""
import pandas as pd

NEEDED = ["transaction_id", "sale_id", "payment_reference", "amount"]


def find_duplicates(file):
    data = pd.read_csv(file)

    missing = [column for column in NEEDED if column not in data.columns]
    if missing:
        raise ValueError("Missing columns: " + ", ".join(missing))

    # sale_id is used as the invoice number.
    # Same invoice + same reference + same amount = duplicate.
    # keep=False marks both the original and the copy.
    repeated = data.duplicated(
        subset=["sale_id", "payment_reference", "amount"], keep=False)
    # Rows without a reference cannot be compared
    is_duplicate = repeated & data["payment_reference"].notna()

    duplicates = data[is_duplicate].sort_values(["sale_id", "transaction_id"])

    return {
        "total_records": len(data),
        "duplicate_records": int(is_duplicate.sum()),
        "normal_records": int((~is_duplicate).sum()),
        "duplicate_invoice_ids": int(duplicates["sale_id"].nunique()),
        "examples": duplicates[NEEDED].head(10).to_dict(orient="records"),
    }
