
with source as (

    select *
    from {{ ref('stg_sales_transactions') }}

),

ranked as (

    select
        *,
        row_number() over (
            partition by sales_id
            order by loaded_at desc
        ) as version_rank

    from source

),

latest_version as (

    select
        sales_id,
        sales_month,
        market_code,
        geography_id,
        product_id,
        units,
        net_sales_local,
        currency_code,
        loaded_at

    from ranked
    where version_rank = 1

)

select *
from latest_version
