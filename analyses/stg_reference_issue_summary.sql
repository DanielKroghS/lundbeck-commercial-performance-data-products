
with reference_issues as (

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

    union all

    select
        'SALES',
        sales.sales_id,
        sales.geography_id,
        'GEOGRAPHY'

    from {{ ref('stg_sales_transactions') }} as sales

    left join {{ ref('stg_geographies') }} as geographies
        on sales.geography_id = geographies.geography_id

    where sales.geography_id is null
       or geographies.geography_id is null

    union all

    select
        'CRM',
        crm.interaction_id,
        crm.product_id,
        'PRODUCT'

    from {{ ref('stg_crm_interactions') }} as crm

    left join {{ ref('stg_products') }} as products
        on crm.product_id = products.product_id

    where crm.product_id is null
       or products.product_id is null

    union all

    select
        'CRM',
        crm.interaction_id,
        crm.geography_id,
        'GEOGRAPHY'

    from {{ ref('stg_crm_interactions') }} as crm

    left join {{ ref('stg_geographies') }} as geographies
        on crm.geography_id = geographies.geography_id

    where crm.geography_id is null
       or geographies.geography_id is null

)

select
    source_table,
    reference_type,
    count(*) as number_of_issues,
    count(distinct record_id) as affected_records

from reference_issues

group by
    source_table,
    reference_type

order by
    source_table,
    reference_type
