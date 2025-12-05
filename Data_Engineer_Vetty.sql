QUESTION 1: Count of purchases per month (excluding refunded purchases)

SELECT 
    DATE_FORMAT(transaction_time, '%Y-%m') AS purchase_month,
    COUNT(*) AS purchase_count
FROM transactions
WHERE refund_time IS NULL  -- Exclude refunded purchases
GROUP BY DATE_FORMAT(transaction_time, '%Y-%m')
ORDER BY purchase_month;


QUESTION 2: How many stores receive at least 5 orders/transactions in October 2020?

SELECT 
    COUNT(*) AS store_count
FROM (
    SELECT 
        store_id,
        COUNT(*) AS order_count
    FROM transactions
    WHERE DATE_FORMAT(transaction_time, '%Y-%m') = '2020-10'
    GROUP BY store_id
    HAVING COUNT(*) >= 5
) AS stores_with_min_orders;


QUESTION 3: Shortest interval (in minutes) from purchase to refund per store

SELECT 
    store_id,
    MIN(TIMESTAMPDIFF(MINUTE, transaction_time, refund_time)) AS shortest_refund_interval_min
FROM transactions
WHERE refund_time IS NOT NULL  -- Only consider refunded transactions
GROUP BY store_id
ORDER BY store_id;


QUESTION 4: Gross transaction value of every store's first order

WITH ranked_orders AS (
    SELECT 
        store_id,
        transaction_id,
        transaction_time,
        gross_transaction_value,
        ROW_NUMBER() OVER (PARTITION BY store_id ORDER BY transaction_time ASC) AS order_rank
    FROM transactions
)
SELECT 
    store_id,
    transaction_id,
    transaction_time AS first_order_time,
    gross_transaction_value
FROM ranked_orders
WHERE order_rank = 1
ORDER BY store_id;


QUESTION 5: Most popular item name buyers order on their first purchase

WITH first_purchases AS (
    SELECT 
        buyer_id,
        transaction_id,
        ROW_NUMBER() OVER (PARTITION BY buyer_id ORDER BY transaction_time ASC) AS purchase_rank
    FROM transactions
    WHERE refund_time IS NULL  -- Exclude refunds
)
SELECT 
    i.item_name,
    COUNT(*) AS item_count
FROM first_purchases fp
JOIN items i ON fp.transaction_id = i.transaction_id
WHERE fp.purchase_rank = 1
GROUP BY i.item_name
ORDER BY item_count DESC
LIMIT 1;


QUESTION 6: Flag for refund processing eligibility (within 72 hours)

SELECT 
    t.*,
    i.item_id,
    i.item_name,
    i.price,
    CASE 
        WHEN t.refund_time IS NOT NULL 
             AND TIMESTAMPDIFF(HOUR, t.transaction_time, t.refund_time) <= 72 
        THEN 'YES'
        WHEN t.refund_time IS NOT NULL 
             AND TIMESTAMPDIFF(HOUR, t.transaction_time, t.refund_time) > 72 
        THEN 'NO'
        ELSE 'NO_REFUND'
    END AS refund_processable
FROM transactions t
LEFT JOIN items i ON t.transaction_id = i.transaction_id
ORDER BY t.transaction_id;


QUESTION 7: Rank by buyer_id and filter for second purchase (exclude refunds)

WITH buyer_purchase_rank AS (
    SELECT 
        t.*,
        i.item_id,
        i.item_name,
        i.price,
        ROW_NUMBER() OVER (PARTITION BY t.buyer_id ORDER BY t.transaction_time ASC) AS purchase_rank
    FROM transactions t
    LEFT JOIN items i ON t.transaction_id = i.transaction_id
    WHERE t.refund_time IS NULL  -- Ignore refunds
)
SELECT 
    buyer_id,
    transaction_id,
    store_id,
    transaction_time,
    item_id,
    item_name,
    price,
    purchase_rank
FROM buyer_purchase_rank
WHERE purchase_rank = 2
ORDER BY buyer_id;

QUESTION 8: Second transaction time per buyer (without MIN/MAX)

WITH ranked_transactions AS (
    SELECT 
        buyer_id,
        transaction_id,
        transaction_time,
        ROW_NUMBER() OVER (PARTITION BY buyer_id ORDER BY transaction_time ASC) AS txn_rank
    FROM transactions
)
SELECT 
    buyer_id,
    transaction_id,
    transaction_time AS second_transaction_time
FROM ranked_transactions
WHERE txn_rank = 2
ORDER BY buyer_id;