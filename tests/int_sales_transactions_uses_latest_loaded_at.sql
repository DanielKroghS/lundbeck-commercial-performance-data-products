with latest_loaded_at as (

    select
        sales_id,
        max(loaded_at) as max_loaded_at

    from {{ ref('stg_sales_transactions') }}

    group by sales_id

)

select
    intermediate.sales_id,
    intermediate.loaded_at,
    latest.max_loaded_at

from {{ ref('int_sales_transactions') }} as intermediate

inner join latest_loaded_at as latest
    on intermediate.sales_id = latest.sales_id

where intermediate.loaded_at != latest.max_loaded_at