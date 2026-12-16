
SELECT
    sales_year,
    market_code,
    product_id,
    COUNT(*) AS number_of_records
FROM {{ ref('mart_product_yoy_growth') }}
GROUP BY
    sales_year,
    market_code,
    product_id
HAVING COUNT(*) > 1
