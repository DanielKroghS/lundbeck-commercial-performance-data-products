
with sales as (

    select *
    from {{ ref('int_sales_transactions') }}

),

products as (

    select *
    from {{ ref('stg_products') }}

),

geographies as (

    select *
    from {{ ref('stg_geographies') }}

),

enriched as (

    select
        sales.*,

        products.product_name,
        products.therapeutic_area,
        products.brand_family,
        products.launch_year,

        geographies.region_name,
        geographies.territory_name,

        case
            when sales.product_id is null
                then 'MISSING_PRODUCT_ID'
            when products.product_id is null
                then 'UNKNOWN_PRODUCT_ID'
            else 'MATCHED'
        end as product_match_status,

        case
            when sales.geography_id is null
                then 'MISSING_GEOGRAPHY_ID'
            when geographies.geography_id is null
                then 'UNKNOWN_GEOGRAPHY_ID'
            when sales.market_code != geographies.market_code
                then 'MARKET_MISMATCH'
            else 'MATCHED'
        end as geography_match_status

    from sales

    left join products
        on sales.product_id = products.product_id

    left join geographies
        on sales.geography_id = geographies.geography_id

)

select *
from enriched
