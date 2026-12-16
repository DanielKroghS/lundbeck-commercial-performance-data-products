
with sales_date_check as (

    select
        'SALES' as source_table,
        sales_id as record_id,
        sales_month as record_date

    from {{ ref('stg_sales_transactions') }}

    where sales_month < '2023-01-01'
       or sales_month > '2025-12-01'
       or sales_month is null

),

crm_date_check as (

    select
        'CRM' as source_table,
        interaction_id as record_id,
        interaction_date as record_date

    from {{ ref('stg_crm_interactions') }}

    where interaction_date < '2023-01-01'
       or interaction_date > '2025-12-31'
       or interaction_date is null

)

select * from sales_date_check

union all

select * from crm_date_check
