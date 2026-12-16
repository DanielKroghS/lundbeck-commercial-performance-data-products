
SELECT *
FROM {{ ref('mart_sales_performance') }}
WHERE
    sales_month IS NULL
    OR market_code IS NULL
    OR currency_code IS NULL