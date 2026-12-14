
with source as (

    select *
    from LUNDBECK_DB.RAW.PRODUCT_MASTER

),

renamed as (

    select
        trim(product_id) as product_id,
        trim(product_name) as product_name,
        nullif(trim(therapeutic_area), '') as therapeutic_area,
        nullif(trim(brand_family), '') as brand_family,
        cast(launch_year as integer) as launch_year

    from source

)

select *
from renamed
