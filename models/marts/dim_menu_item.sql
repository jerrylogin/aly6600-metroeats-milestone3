select
    {{ dbt_utils.generate_surrogate_key(['item_id']) }} as item_key,
    item_id as item_natural_key,
    item_name,
    item_category,
    base_price,
    catalog_restaurant_id,
    -- Catalog restaurant name for conflict analysis vs order restaurant.
    restaurant.restaurant_name as catalog_restaurant_name,
    restaurant.cuisine as catalog_cuisine
from {{ ref('stg_menu_items') }} as item
left join {{ ref('stg_restaurants') }} as restaurant
    on item.catalog_restaurant_id = restaurant.restaurant_id
