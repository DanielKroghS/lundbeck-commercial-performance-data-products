
SELECT
    sales_month,
    market_code,
    currency_code,
    product_id,
    COUNT(*) AS number_of_records
FROM {{ ref('mart_sales_performance') }}
GROUP BY
    sales_month,
    market_code,
    currency_code,
    product_id
HAVING COUNT(*) > 1
