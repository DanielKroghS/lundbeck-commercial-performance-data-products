
SELECT
    activity_month,
    market_code,
    product_id,
    COUNT(*) AS number_of_records
FROM {{ ref('mart_crm_sales_performance') }}
GROUP BY
    activity_month,
    market_code,
    product_id
HAVING COUNT(*) > 1
