# Vetty_Data_Engineering_Assignment
This repository contains my solutions to the Vetty Data Engineer Intern SQL Assessment.

**1. Count of purchases per month (excluding refunded purchases)**
Logic Used:

Filter out refunded rows using refund_time IS NULL.

Convert date to YYYY-MM format using DATE_FORMAT.

Group by month and count all valid purchases.
**
2. Number of stores with ≥5 orders in October 2020**
Logic Used:

Filter transactions where the month equals '2020-10'.

Group results by store_id.

Count transactions per store.

Keep only those where count ≥ 5.

**3. Shortest purchase-to-refund interval per store**
Logic Used:

Consider only refunded transactions (refund_time IS NOT NULL).

Use TIMESTAMPDIFF(MINUTE, transaction_time, refund_time) to compute differences.

Group by each store and get the minimum interval.

**4. Gross value of the first order for each store**
Logic Used:

Rank each store’s orders using ROW_NUMBER() in ascending order of time.

The row with rank = 1 is that store’s first order.

Return its gross_transaction_value.

**5. Most popular item ordered on buyers’ first purchase**
Logic Used:

Find each buyer’s first transaction using row ranking.

Join these first purchases with the items table to get item names.

Count how many times each item appears.

Select the most frequent item.

**6. Create a flag for refund eligibility (within 72 hours)**
Logic Used:

Use TIMESTAMPDIFF(HOUR, transaction_time, refund_time) to measure time difference.

If refund exists AND difference ≤ 72 → YES

If refund exists but difference > 72 → NO

If no refund at all → NO_REFUND

**7. Rank purchases per buyer and return the second purchase (ignoring refunds)**
Logic Used:

Ignore refunded transactions (refund_time IS NULL).

Rank each buyer’s purchases from earliest to latest.

Return only rows with purchase_rank = 2.

**8. Find the second transaction time per buyer (without MIN/MAX)**
Logic Used:

Use ROW_NUMBER() to assign increasing rank to every buyer’s transactions.

Select the row where rank = 2.

This avoids using MIN or MAX and works even with many transactions.
