with source as (

    select * from {{ source('raw', 'drivers') }}

),

renamed as (

    select
        cast(driver_id as integer) as driver_id,
        trim(driver_name) as driver_name,
        {{ titlecase('vehicle_type') }} as vehicle_type,
        {{ titlecase('region') }} as region,
        cast(hire_date as date) as hire_date,
        {{ titlecase('status') }} as driver_status
    from source

)

select * from renamed
