
with crm as (

    select *
    from {{ ref('stg_crm_interactions') }}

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
        crm.*,

        products.product_name,
        products.therapeutic_area,
        products.brand_family,
        products.launch_year,

        geographies.region_name,
        geographies.territory_name,
        geographies.currency_code,

        case
            when crm.product_id is null
                then 'MISSING_PRODUCT_ID'
            when products.product_id is null
                then 'UNKNOWN_PRODUCT_ID'
            else 'MATCHED'
        end as product_match_status,

        case
            when crm.geography_id is null
                then 'MISSING_GEOGRAPHY_ID'
            when geographies.geography_id is null
                then 'UNKNOWN_GEOGRAPHY_ID'
            when crm.market_code != geographies.market_code
                then 'MARKET_MISMATCH'
            else 'MATCHED'
        end as geography_match_status

    from crm

    left join products
        on crm.product_id = products.product_id

    left join geographies
        on crm.geography_id = geographies.geography_id

)

select *
from enriched
