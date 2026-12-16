
WITH source_sales AS (

    SELECT COUNT(DISTINCT sales_id) AS source_transactions
    FROM {{ ref('int_sales_enriched') }}

),

mart_sales AS (

    SELECT SUM(number_of_transactions) AS mart_transactions
    FROM {{ ref('mart_sales_performance') }}

)

SELECT *
FROM source_sales
CROSS JOIN mart_sales
WHERE source_transactions != mart_transactions
