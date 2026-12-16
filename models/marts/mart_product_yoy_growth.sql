
with annual_sales as (

    select
        year(sales_month) as sales_year,
        market_code,
        product_id,
        product_name,
        sum(units) as total_units

    from {{ ref('int_sales_enriched') }}

    group by
        year(sales_month),
        market_code,
        product_id,
        product_name

),

with_previous_year as (

    select
        *,

        lag(total_units) over (
            partition by market_code, product_id
            order by sales_year
        ) as previous_year_units,

        lag(sales_year) over (
            partition by market_code, product_id
            order by sales_year
        ) as previous_available_year

    from annual_sales

),

final as (

    select
        sales_year,
        market_code,
        product_id,
        product_name,
        total_units,

        case
            when previous_available_year = sales_year - 1
                then previous_year_units
            else null
        end as previous_year_units,

        case
            when previous_available_year = sales_year - 1
                then total_units - previous_year_units
            else null
        end as unit_change,

        case
            when previous_available_year = sales_year - 1
                and previous_year_units != 0
                then
                    (total_units - previous_year_units)
                    / previous_year_units * 100
            else null
        end as yoy_growth_pct

    from with_previous_year

)

select *
from final
