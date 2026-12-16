{{ config(severity='warn') }}
with sales_product_check as (

    select
        'SALES' as source_table,
        sales.sales_id as record_id,
        sales.product_id as reference_id,
        'PRODUCT' as reference_type

    from {{ ref('stg_sales_transactions') }} as sales

    left join {{ ref('stg_products') }} as products
        on sales.product_id = products.product_id

    where sales.product_id is null
       or products.product_id is null

),

sales_geography_check as (

    select
        'SALES' as source_table,
        sales.sales_id as record_id,
        sales.geography_id as reference_id,
        'GEOGRAPHY' as reference_type

    from {{ ref('stg_sales_transactions') }} as sales

    left join {{ ref('stg_geographies') }} as geographies
        on sales.geography_id = geographies.geography_id

    where sales.geography_id is null
       or geographies.geography_id is null

),

crm_product_check as (

    select
        'CRM' as source_table,
        crm.interaction_id as record_id,
        crm.product_id as reference_id,
        'PRODUCT' as reference_type

    from {{ ref('stg_crm_interactions') }} as crm

    left join {{ ref('stg_products') }} as products
        on crm.product_id = products.product_id

    where crm.product_id is null
       or products.product_id is null

),

crm_geography_check as (

    select
        'CRM' as source_table,
        crm.interaction_id as record_id,
        crm.geography_id as reference_id,
        'GEOGRAPHY' as reference_type

    from {{ ref('stg_crm_interactions') }} as crm

    left join {{ ref('stg_geographies') }} as geographies
        on crm.geography_id = geographies.geography_id

    where crm.geography_id is null
       or geographies.geography_id is null

)

select * from sales_product_check

union all

select * from sales_geography_check

union all

select * from crm_product_check

union all

select * from crm_geography_check
