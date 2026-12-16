SELECT
    sales_id,
    COUNT(*) AS number_of_records
FROM {{ ref('int_sales_enriched') }}
GROUP BY sales_id
HAVING COUNT(*) > 1