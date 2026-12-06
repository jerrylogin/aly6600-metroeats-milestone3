with source as (

    select * from {{ source('raw', 'menu_items') }}

),

renamed as (

    select
        cast(item_id as integer) as item_id,
        cast(restaurant_id as integer) as catalog_restaurant_id,
        trim(item_name) as item_name,
        -- Case-fold categories so Entree/ENTREE/entree collapse (M1 Observation 1).
        {{ titlecase('item_category') }} as item_category,
        cast(base_price as decimal(10, 2)) as base_price
    from source

)

select * from renamed
