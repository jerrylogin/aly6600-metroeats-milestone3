select
    {{ dbt_utils.generate_surrogate_key(['restaurant_id']) }} as restaurant_key,
    restaurant_id as restaurant_natural_key,
    restaurant_name,
    cuisine,
    city,
    state_code,
    zip_code,
    commission_rate,
    is_active_flag,
    case when is_active_flag = 1 then 'Active' else 'Inactive' end as active_status
from {{ ref('stg_restaurants') }}
