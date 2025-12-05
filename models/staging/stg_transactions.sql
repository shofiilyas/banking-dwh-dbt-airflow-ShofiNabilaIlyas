{{ config(
    materialized='view',
    tags=['staging', 'transactions']
) }}

WITH source AS (
    SELECT * FROM {{ ref('transactions') }}
),

cleaned AS (
    SELECT
        transaction_id,
        account_id,
        transaction_date::date AS transaction_date,
        transaction_time::time AS transaction_time,

        CASE
            WHEN TRIM(UPPER(transaction_type)) = 'TRANSFER IN'  THEN 'TRANSFER'
            WHEN TRIM(UPPER(transaction_type)) = 'TRANSFER OUT' THEN 'TRANSFER'
            WHEN TRIM(UPPER(transaction_type)) = 'DEPOSIT' THEN 'DEPOSIT'
            WHEN TRIM(UPPER(transaction_type)) = 'WITHDRAWAL' THEN 'WITHDRAWAL'
            WHEN TRIM(UPPER(transaction_type)) = 'PAYMENT' THEN 'PAYMENT'
            ELSE 'PAYMENT'
        END AS transaction_type,

        amount,
        balance_after,
        UPPER(merchant_name) AS merchant_name,
        UPPER(merchant_category) AS merchant_category,
        UPPER(channel) AS channel,
        UPPER(location) AS location,
        UPPER(description) AS description,

        CASE
            WHEN TRIM(UPPER(status)) = 'COMPLETED' THEN 'SUCCESS'
            WHEN TRIM(UPPER(status)) = 'FAILED' THEN 'FAILED'
            ELSE 'PENDING'
        END AS status

    FROM source
)

SELECT * FROM cleaned
