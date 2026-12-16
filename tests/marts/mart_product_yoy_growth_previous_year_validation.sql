
WITH annual_sales AS (

    SELECT
        YEAR(sales_month) AS sales_year,
        market_code,
        product_id,
        SUM(units) AS total_units

    FROM {{ ref('int_sales_enriched') }}

    GROUP BY
        YEAR(sales_month),
        market_code,
        product_id

),

expected_previous_year AS (

    SELECT
        *,
        LAG(sales_year) OVER (
            PARTITION BY market_code, product_id
            ORDER BY sales_year
        ) AS previous_available_year,

        LAG(total_units) OVER (
            PARTITION BY market_code, product_id
            ORDER BY sales_year
        ) AS expected_previous_year_units

    FROM annual_sales

)

SELECT
    mart.sales_year,
    mart.market_code,
    mart.product_id,
    mart.previous_year_units,
    mart.unit_change,
    mart.yoy_growth_pct,
    expected.previous_available_year

FROM {{ ref('mart_product_yoy_growth') }} AS mart

INNER JOIN expected_previous_year AS expected
    ON mart.sales_year = expected.sales_year
    AND mart.market_code = expected.market_code
    AND mart.product_id = expected.product_id

WHERE
    (
        expected.previous_available_year = mart.sales_year - 1
        AND (
            mart.previous_year_units IS NULL
            OR mart.previous_year_units != expected.expected_previous_year_units
        )
    )
    OR
    (
        (
            expected.previous_available_year IS NULL
            OR expected.previous_available_year != mart.sales_year - 1
        )
        AND (
            mart.previous_year_units IS NOT NULL
            OR mart.unit_change IS NOT NULL
            OR mart.yoy_growth_pct IS NOT NULL
        )
    )
