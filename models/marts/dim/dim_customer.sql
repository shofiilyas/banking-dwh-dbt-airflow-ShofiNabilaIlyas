{{ config(
    materialized='table',
    tags=['mart', 'dimension']
) }}

WITH src AS (
    SELECT *
    FROM {{ ref('stg_customers') }}
)

SELECT
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    gender,
    date_of_birth,
    address,
    city,
    state,
    postal_code,
    country,
    created_at
FROM src;
