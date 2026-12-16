
WITH source_sales AS (

    SELECT
        COUNT(DISTINCT sales_id) AS source_transactions,
        SUM(units) AS source_units,
        SUM(net_sales_local) AS source_sales

    FROM {{ ref('int_sales_enriched') }}

),

mart_sales AS (

    SELECT
        SUM(number_of_transactions) AS mart_transactions,
        SUM(total_units) AS mart_units,
        SUM(total_sales_local) AS mart_sales

    FROM {{ ref('mart_crm_sales_performance') }}

)

SELECT *
FROM source_sales
CROSS JOIN mart_sales

WHERE
    source_transactions != mart_transactions
    OR source_units != mart_units
    OR source_sales != mart_sales
