{{ config(
    materialized='view',
    tags=['staging', 'accounts']
) }}

WITH source AS (
    SELECT * FROM {{ ref('accounts') }}
),

cleaned AS (
    SELECT
        account_id,
        customer_id,
        account_number,
        UPPER(account_type),
        UPPER(account_status),
        open_date::DATE AS open_date,
        close_date::DATE AS close_date,
        branch_id,
        UPPER(branch_name),
        interest_rate::FLOAT AS interest_rate,
        minimum_balance,
        current_balance,
        currency,
        last_transaction_date::DATE AS last_transaction_date
    FROM source
)

SELECT * FROM cleaned
