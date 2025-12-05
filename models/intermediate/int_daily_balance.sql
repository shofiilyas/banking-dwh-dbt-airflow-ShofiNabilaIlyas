{{ config(
    materialized='table',
    tags=['intermediate', 'daily_balance']
) }}

WITH tx AS (
    SELECT
        account_id,
        transaction_date,
        balance_after
    FROM {{ ref('stg_transactions') }}
),

last_tx_per_day AS (
    SELECT
        account_id,
        transaction_date,
        MAX(balance_after) AS end_of_day_balance
    FROM tx
    GROUP BY 1, 2
),

calendar AS (
    SELECT
        a.account_id,
        d.day::date AS transaction_date
    FROM {{ ref('stg_accounts') }} a
    CROSS JOIN (
        SELECT
            GENERATE_SERIES(
                (SELECT MIN(transaction_date) FROM tx),
                (SELECT MAX(transaction_date) FROM tx),
                INTERVAL '1 day'
            ) AS day
    ) d
),

joined AS (
    SELECT
        c.account_id,
        c.transaction_date,
        l.end_of_day_balance
    FROM calendar c
    LEFT JOIN last_tx_per_day l
        ON c.account_id = l.account_id
       AND c.transaction_date = l.transaction_date
),

filled AS (
    SELECT
        account_id,
        transaction_date,
        COALESCE(
            end_of_day_balance,
            LAG(end_of_day_balance) OVER (
                PARTITION BY account_id ORDER BY transaction_date
            )
        ) AS daily_balance
    FROM joined
)

SELECT *
FROM filled
ORDER BY account_id, transaction_date;
