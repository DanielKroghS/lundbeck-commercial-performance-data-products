
with sales as (

    select
        year(sales_month) as sales_year,
        month(sales_month) as sales_month_number,
        date_trunc('month', sales_month) as activity_month,
        market_code,
        currency_code,
        product_id,
        product_name,
        sum(units) as total_units,
        sum(net_sales_local) as total_sales_local,
        count(distinct sales_id) as number_of_transactions

    from {{ ref('int_sales_enriched') }}

    group by
        year(sales_month),
        month(sales_month),
        date_trunc('month', sales_month),
        market_code,
        currency_code,
        product_id,
        product_name

),

crm as (

    select
        date_trunc('month', interaction_date) as activity_month,
        market_code,
        product_id,
        count(distinct interaction_id) as completed_interactions

    from {{ ref('int_crm_interactions') }}

    where interaction_status = 'COMPLETED'

    group by
        date_trunc('month', interaction_date),
        market_code,
        product_id

),

final as (

    select
        sales.activity_month,
        sales.market_code,
        sales.currency_code,
        sales.product_id,
        sales.product_name,
        sales.total_units,
        sales.total_sales_local,
        sales.number_of_transactions,

        coalesce(
            crm.completed_interactions,
            0
        ) as completed_interactions

    from sales

    left join crm
        on sales.activity_month = crm.activity_month
        and sales.market_code = crm.market_code
        and sales.product_id = crm.product_id

)

select *
from final
