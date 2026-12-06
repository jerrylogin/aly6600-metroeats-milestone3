-- Order-line extract. Tip is intentionally left on every line here; intermediate
-- models collapse it to order grain before it reaches fct_orders.

with source as (

    select * from {{ source('raw', 'orders') }}

),

renamed as (

    select
        cast(order_id as integer) as order_id,
        cast(order_datetime as timestamp) as order_datetime,
        cast(order_datetime as date) as order_date,
        cast(customer_id as integer) as customer_id,
        cast(restaurant_id as integer) as order_restaurant_id,
        cast(driver_id as integer) as driver_id,
        cast(item_id as integer) as item_id,
        cast(unit_price as decimal(10, 2)) as unit_price,
        cast(quantity as integer) as quantity,
        cast(line_total as decimal(12, 2)) as line_total,
        cast(discount as decimal(10, 2)) as discount_amount,
        cast(tip as decimal(10, 2)) as tip_amount,
        lower(trim(payment_method)) as payment_method,
        {{ titlecase('order_status') }} as order_status
    from source

)

select * from renamed
