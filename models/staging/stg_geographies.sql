
with source as (

    select *
    from LUNDBECK_DB.RAW.GEOGRAPHY_MASTER

),

renamed as (

    select
        trim(geography_id) as geography_id,
        upper(trim(market_code)) as market_code,
        trim(region_name) as region_name,
        trim(territory_name) as territory_name,
        upper(trim(currency_code)) as currency_code

    from source

)

select *
from renamed
