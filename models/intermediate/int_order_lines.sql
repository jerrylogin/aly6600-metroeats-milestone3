-- Assign a stable line_no within each order (M1 Observation 3: no natural line key).
-- Keep transaction unit_price on the line; do not replace with menu base_price.

with ranked as (

    select
        order_id,
        order_datetime,
        order_date,
        customer_id,
        order_restaurant_id,
        driver_id,
        item_id,
        unit_price,
        quantity,
        line_total,
        discount_amount,
        tip_amount,
        payment_method,
        order_status,
        row_number() over (
            partition by order_id
            order by item_id, quantity, unit_price, coalesce(discount_amount, -1), tip_amount
        ) as line_no
    from {{ ref('stg_orders') }}

)

select
    order_id,
    line_no,
    order_datetime,
    order_date,
    customer_id,
    order_restaurant_id as restaurant_id,
    driver_id,
    item_id,
    unit_price,
    quantity,
    line_total,
    discount_amount,
    payment_method,
    order_status,
    -- Surrogate for the line fact (order_id + line_no is unique after ranking).
    (order_id * 1000 + line_no) as order_line_key
from ranked
