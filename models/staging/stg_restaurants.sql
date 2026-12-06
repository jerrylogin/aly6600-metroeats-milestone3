with source as (

    select * from {{ source('raw', 'restaurants') }}

),

renamed as (

    select
        cast(restaurant_id as integer) as restaurant_id,
        trim(restaurant_name) as restaurant_name,
        {{ titlecase('cuisine') }} as cuisine,
        lpad(cast(cast(zip as integer) as varchar), 5, '0') as zip_code,
        trim(city) as city,
        upper(trim(state)) as state_code,
        cast(commission_rate as decimal(5, 4)) as commission_rate,
        cast(is_active as integer) as is_active_flag
    from source

)

select * from renamed
