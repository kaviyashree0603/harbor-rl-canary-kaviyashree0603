#!/usr/bin/env python3
"""Intentionally flawed starter program for the Harbor debugging task."""
import csv
import json
import sys


def reconcile(path):
    total = 0.0
    valid_count = 0
    failed_count = 0
    latest = {}

    with open(path, newline="", encoding="utf-8") as handle:
        for row in csv.DictReader(handle):
            tx_id = row.get("tx_id", "")
            # BUG 3: no timestamp parsing or deduplication; every row is counted.
            latest[tx_id] = row

    for row in latest.values():
        status = (row.get("status") or "").strip().upper()
        # BUG 2: PENDING is incorrectly treated as VALID; floats are used for money.
        if status in ("VALID", "PENDING"):
            total += float(row.get("amount", "0"))
            valid_count += 1
        elif status == "FAILED":
            failed_count += 1

    return {
        "total_valid_amount": round(total, 2),
        "valid_count": valid_count,
        "failed_count": failed_count,
    }


if __name__ == "__main__":
    # BUG 1: reads the second positional argument instead of the first.
    if len(sys.argv) < 2:
        print("usage: reconcile.py INPUT.csv", file=sys.stderr)
        sys.exit(2)
    print(json.dumps(reconcile(sys.argv[2])))
