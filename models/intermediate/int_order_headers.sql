-- Collapse order-line extract to true order grain for tip and header attributes.
-- Tip is identical across lines of the same order (M1 Observation 2); MAX is safe.

select
    order_id,
    min(order_datetime) as order_datetime,
    min(order_date) as order_date,
    max(customer_id) as customer_id,
    max(order_restaurant_id) as restaurant_id,
    max(driver_id) as driver_id,
    max(payment_method) as payment_method,
    max(order_status) as order_status,
    max(tip_amount) as tip_amount,
    count(*) as line_count,
    sum(line_total) as merchandise_total,
    sum(coalesce(discount_amount, 0)) as discount_total_known,
    sum(case when discount_amount is null then 1 else 0 end) as lines_missing_discount,
    order_id as order_key
from {{ ref('stg_orders') }}
group by order_id
