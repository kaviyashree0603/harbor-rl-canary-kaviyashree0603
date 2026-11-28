# Repair the payment reconciliation CLI

The program `/app/reconcile.py` reads a CSV file with the columns:

`tx_id,timestamp,amount,status`

It must print one JSON object to standard output with exactly these keys:

- `total_valid_amount`: sum of the amounts for the final valid transactions, represented as a decimal number rounded to two decimal places.
- `valid_count`: number of final transactions whose status is `VALID`.
- `failed_count`: number of final transactions whose status is `FAILED`.

Business rules:

1. A row is usable only when all four fields are present, the amount is a valid decimal number, and the timestamp is a valid ISO-8601 timestamp with a timezone.
2. A transaction's status is one of `VALID`, `FAILED`, or `PENDING`. `PENDING` transactions are excluded from both counts and from the amount.
3. A `tx_id` may occur more than once. Keep only the row with the latest timestamp for each transaction ID. Compare timestamps as actual instants, including their timezone offsets.
4. If two rows for the same ID have the same instant, keep the later row in the CSV.
5. Use decimal arithmetic for money and round the final sum to two decimal places using conventional half-up rounding.
6. The command-line interface is `python /app/reconcile.py INPUT.csv`. Print only the JSON result to standard output. Invalid command-line usage should exit with a non-zero status and a useful error message.

Fix the program without changing its required input format or output keys.
