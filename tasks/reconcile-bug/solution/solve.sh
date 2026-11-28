#!/bin/bash
set -euo pipefail

cat > /app/reconcile.py <<'PY'
#!/usr/bin/env python3
import argparse
import csv
import json
from datetime import datetime, timezone
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP


def parse_timestamp(value):
    value = value.strip()
    if value.endswith("Z"):
        value = value[:-1] + "+00:00"
    parsed = datetime.fromisoformat(value)
    if parsed.tzinfo is None or parsed.utcoffset() is None:
        raise ValueError("timestamp must include a timezone")
    return parsed.astimezone(timezone.utc)


def reconcile(path):
    latest = {}
    with open(path, newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        required = {"tx_id", "timestamp", "amount", "status"}
        if not required.issubset(set(reader.fieldnames or [])):
            raise ValueError("CSV must contain tx_id,timestamp,amount,status")
        for row in reader:
            try:
                tx_id = (row.get("tx_id") or "").strip()
                status = (row.get("status") or "").strip().upper()
                amount_text = (row.get("amount") or "").strip()
                if not tx_id or status not in {"VALID", "FAILED", "PENDING"}:
                    continue
                timestamp = parse_timestamp(row.get("timestamp") or "")
                amount = Decimal(amount_text)
                if not amount.is_finite():
                    continue
            except (ValueError, InvalidOperation, TypeError):
                continue

            previous = latest.get(tx_id)
            # >= makes a later CSV row win when timestamps represent the same instant.
            if previous is None or timestamp >= previous[0]:
                latest[tx_id] = (timestamp, amount, status)

    total = sum(
        (amount for _, amount, status in latest.values() if status == "VALID"),
        Decimal("0.00"),
    ).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    valid_count = sum(1 for _, _, status in latest.values() if status == "VALID")
    failed_count = sum(1 for _, _, status in latest.values() if status == "FAILED")
    return {
        "total_valid_amount": float(total),
        "valid_count": valid_count,
        "failed_count": failed_count,
    }


def main():
    parser = argparse.ArgumentParser(description="Reconcile payment transactions")
    parser.add_argument("input_csv", help="path to transaction CSV")
    args = parser.parse_args()
    print(json.dumps(reconcile(args.input_csv), separators=(",", ":")))


if __name__ == "__main__":
    main()
PY
chmod +x /app/reconcile.py
