{{ config(
    materialized='view',
    tags=['staging', 'customers']
) }}

WITH source AS (
    SELECT * FROM {{ ref('customers') }}
),

cleaned AS (
    SELECT
        customer_id,
        UPPER(first_name) AS first_name,
        UPPER(last_name) AS last_name,
        first_name || ' ' || last_name AS full_name,
        date_of_birth::Date AS date_of_birth,
        gender,
        UPPER(email) AS email,
        phone,
        UPPER(address) AS address,
        UPPER(city) AS city,
        UPPER(province) AS province,
        postal_code,
        UPPER(occupation) AS occupation,
        UPPER(income_level) AS income_level,
        risk_rating,
        registration_date::DATE AS registration_date,
        last_updated::DATE AS last_updated
    FROM source
)

SELECT * FROM cleaned
