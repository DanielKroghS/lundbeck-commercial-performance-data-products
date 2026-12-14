
with source as (

    select *
    from LUNDBECK_DB.RAW.SALES_TRANSACTIONS

),

renamed as (

    select
        trim(sales_id) as sales_id,
        cast(month as date) as sales_month,
        upper(trim(market_code)) as market_code,
        trim(geography_id) as geography_id,
        nullif(trim(product_id), '') as product_id,
        cast(units as integer) as units,
        cast(net_sales_local as number(18,2)) as net_sales_local,
        upper(trim(currency_code)) as currency_code,
        cast(loaded_at as date) as loaded_at

    from source

)

select *
from renamed
