
select
    sales_id,
    count(*) as number_of_records

from {{ ref('int_sales_transactions') }}

group by sales_id

having count(*) > 1
