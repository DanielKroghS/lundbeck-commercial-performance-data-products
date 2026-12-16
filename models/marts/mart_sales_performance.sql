
with sales as (

    select *
    from {{ ref('int_sales_enriched') }}

),

aggregated as (

    select
        sales_month,
        market_code,
        currency_code,
        product_id,

        coalesce(
            product_name,
            'Unknown / unmatched product'
        ) as product_name,

        therapeutic_area,
        brand_family,

        sum(units) as total_units,
        sum(net_sales_local) as total_sales_local,
        count(distinct sales_id) as number_of_transactions,

        sum(
            case
                when product_match_status != 'MATCHED' then 1
                else 0
            end
        ) as unmatched_product_records,

        sum(
            case
                when geography_match_status != 'MATCHED' then 1
                else 0
            end
        ) as unmatched_geography_records

    from sales

    group by
        sales_month,
        market_code,
        currency_code,
        product_id,
        product_name,
        therapeutic_area,
        brand_family

)

select *
from aggregated
