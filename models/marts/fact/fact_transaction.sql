{{ config(
    materialized='table',
    tags=['mart', 'fact']
) }}

WITH tx AS (
    SELECT *
    FROM {{ ref('stg_transactions') }}
),

acct AS (
    SELECT *
    FROM {{ ref('stg_accounts') }}
),

cust AS (
    SELECT *
    FROM {{ ref('dim_customer') }}
)

SELECT
    t.transaction_id,
    t.transaction_date,
    t.transaction_time,
    t.transaction_type,
    t.amount,
    t.balance_after,
    t.merchant_name,
    t.merchant_category,
    t.channel,
    t.location,
    t.description,
    t.status,

    -- joining keys
    a.account_id,
    a.account_type,
    a.opened_date,
    a.closed_date,

    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.city,
    c.country

FROM tx t
LEFT JOIN acct a
    ON t.account_id = a.account_id
LEFT JOIN cust c
    ON a.customer_id = c.customer_id;
