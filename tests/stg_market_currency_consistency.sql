
with sales_currency_check as (

    select
        'SALES' as source_table,
        sales_id as record_id,
        market_code,
        currency_code

    from {{ ref('stg_sales_transactions') }}

    where
        (market_code in ('DE', 'FR') and currency_code != 'EUR')
        or
        (market_code = 'JP' and currency_code != 'JPY')

),

geography_currency_check as (

    select
        'GEOGRAPHY' as source_table,
        geography_id as record_id,
        market_code,
        currency_code

    from {{ ref('stg_geographies') }}

    where
        (market_code in ('DE', 'FR') and currency_code != 'EUR')
        or
        (market_code = 'JP' and currency_code != 'JPY')

)

select * from sales_currency_check

union all

select * from geography_currency_check
