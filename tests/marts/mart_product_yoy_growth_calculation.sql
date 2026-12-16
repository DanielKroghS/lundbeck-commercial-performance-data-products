
SELECT *
FROM {{ ref('mart_product_yoy_growth') }}
WHERE
    (
        previous_year_units IS NOT NULL
        AND unit_change != total_units - previous_year_units
    )
    OR
    (
        previous_year_units IS NOT NULL
        AND previous_year_units != 0
        AND ABS(
            yoy_growth_pct -
            (
                (total_units - previous_year_units)
                / previous_year_units * 100
            )
        ) > 0.000001
    )
