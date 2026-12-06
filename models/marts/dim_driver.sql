-- Grain: one row per driver (Type 1 for name/vehicle; status treated Type 1 in this mart
-- because the extract is a current snapshot — see SCD table in Milestone3.md).

select
    {{ dbt_utils.generate_surrogate_key(['driver_id']) }} as driver_key,
    driver_id as driver_natural_key,
    driver_name,
    vehicle_type,
    region,
    hire_date,
    driver_status,
    -- Split display name for the "5–8 attributes" dimension contract.
    split_part(driver_name, ' ', 1) as first_name,
    nullif(trim(substr(driver_name, length(split_part(driver_name, ' ', 1)) + 2)), '') as last_name
from {{ ref('stg_drivers') }}
