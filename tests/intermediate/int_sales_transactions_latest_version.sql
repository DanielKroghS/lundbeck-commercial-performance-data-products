
select
    sales_id,
    loaded_at,
    count(*) as number_of_records

from {{ ref('stg_sales_transactions') }}

group by
    sales_id,
    loaded_at

having count(*) > 1
