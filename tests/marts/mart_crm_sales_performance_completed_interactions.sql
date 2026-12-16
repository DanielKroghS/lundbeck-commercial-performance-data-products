
WITH expected_crm AS (

    SELECT
        DATE_TRUNC('MONTH', interaction_date) AS activity_month,
        market_code,
        product_id,
        COUNT(DISTINCT interaction_id) AS expected_interactions

    FROM {{ ref('int_crm_interactions') }}

    WHERE interaction_status = 'COMPLETED'

    GROUP BY
        DATE_TRUNC('MONTH', interaction_date),
        market_code,
        product_id

)

SELECT
    mart.activity_month,
    mart.market_code,
    mart.product_id,
    mart.completed_interactions,
    COALESCE(expected.expected_interactions, 0) AS expected_interactions

FROM {{ ref('mart_crm_sales_performance') }} AS mart

LEFT JOIN expected_crm AS expected
    ON mart.activity_month = expected.activity_month
    AND mart.market_code = expected.market_code
    AND mart.product_id = expected.product_id

WHERE
    mart.completed_interactions
    != COALESCE(expected.expected_interactions, 0)
