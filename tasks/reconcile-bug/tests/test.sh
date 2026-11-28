#!/bin/bash
set -euo pipefail

REWARD_FILE="/logs/verifier/reward.txt"
mkdir -p "$(dirname "$REWARD_FILE")"

python - <<'PY'
import csv
import json
import os
import random
import subprocess
import sys
import tempfile
from decimal import Decimal

PROGRAM = "/app/reconcile.py"
WEIGHTS = (0.20, 0.30, 0.50)


def run_case(rows, expected):
    with tempfile.NamedTemporaryFile(mode="w", newline="", suffix=".csv", delete=False) as f:
        writer = csv.writer(f)
        writer.writerow(["tx_id", "timestamp", "amount", "status"])
        writer.writerows(rows)
        path = f.name
    try:
        proc = subprocess.run(
            [sys.executable, PROGRAM, path],
            text=True, capture_output=True, timeout=5
        )
        if proc.returncode != 0:
            return False
        actual = json.loads(proc.stdout)
        return (
            set(actual) == {"total_valid_amount", "valid_count", "failed_count"}
            and Decimal(str(actual["total_valid_amount"])) == Decimal(str(expected["total_valid_amount"]))
            and actual["valid_count"] == expected["valid_count"]
            and actual["failed_count"] == expected["failed_count"]
        )
    except Exception:
        return False
    finally:
        os.unlink(path)


# Check 1 (0.20): basic CLI, valid input and JSON contract.
c1 = run_case(
    [["A", "2026-01-01T10:00:00+00:00", "10.25", "VALID"]],
    {"total_valid_amount": "10.25", "valid_count": 1, "failed_count": 0},
)

# Check 2 (0.30): PENDING is excluded, FAILED is counted, and decimal sums are exact.
c2 = run_case(
    [
        ["A", "2026-01-01T10:00:00Z", "0.10", "VALID"],
        ["B", "2026-01-01T10:01:00Z", "0.20", "VALID"],
        ["C", "2026-01-01T10:02:00Z", "500.00", "PENDING"],
        ["D", "2026-01-01T10:03:00Z", "7.00", "FAILED"],
    ],
    {"total_valid_amount": "0.30", "valid_count": 2, "failed_count": 1},
)

# Check 3 (0.50): latest timestamp wins across offsets; later CSV row wins ties.
# The second row for X is 11:00 UTC (later than 10:30 UTC); Y tie resolves to second row.
c3 = run_case(
    [
        ["X", "2026-02-01T10:30:00+00:00", "90.00", "VALID"],
        ["X", "2026-02-01T13:00:00+02:00", "4.25", "VALID"],
        ["Y", "2026-02-01T10:00:00Z", "8.00", "FAILED"],
        ["Y", "2026-02-01T11:00:00+01:00", "3.50", "VALID"],
    ],
    {"total_valid_amount": "7.75", "valid_count": 2, "failed_count": 0},
)

# Add changing, generated input to make fixed-output stubs unreliable.
rng = random.Random(20261128)
random_rows = []
expected_total = Decimal("0")
expected_valid = 0
expected_failed = 0
for i in range(17):
    status = rng.choice(["VALID", "FAILED", "PENDING"])
    cents = rng.randint(1, 9000)
    amount = f"{cents // 100}.{cents % 100:02d}"
    random_rows.append([f"R{i}", f"2026-03-01T{i:02d}:00:00+00:00", amount, status])
    if status == "VALID":
        expected_total += Decimal(amount)
        expected_valid += 1
    elif status == "FAILED":
        expected_failed += 1
c3 = c3 and run_case(
    random_rows,
    {
        "total_valid_amount": str(expected_total.quantize(Decimal("0.01"))),
        "valid_count": expected_valid,
        "failed_count": expected_failed,
    },
)

score = sum(weight for passed, weight in zip((c1, c2, c3), WEIGHTS) if passed)
with open("/logs/verifier/reward.txt", "w", encoding="utf-8") as f:
    f.write(f"{score:.2f}\n")
print(f"check1={int(c1)} check2={int(c2)} check3={int(c3)} reward={score:.2f}")
PY
