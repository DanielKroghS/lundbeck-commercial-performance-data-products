
with source as (

    select *
    from LUNDBECK_DB.RAW.CRM_INTERACTIONS

),

renamed as (

    select
        trim(interaction_id) as interaction_id,
        cast(interaction_date as date) as interaction_date,
        upper(trim(market_code)) as market_code,
        trim(geography_id) as geography_id,
        nullif(trim(product_id), '') as product_id,
        nullif(trim(hcp_id), '') as hcp_id,
        nullif(trim(channel), '') as channel,
        upper(trim(interaction_status)) as interaction_status

    from source

)

select *
from renamed
