-- Clean customer master. Geographic and loyalty attributes are SCD Type 2
-- candidates; history is captured in customers_snapshot, not overwritten here.

with source as (

    select * from {{ source('raw', 'customers') }}

),

renamed as (

    select
        cast(customer_id as integer) as customer_id,
        trim(first_name) as first_name,
        trim(last_name) as last_name,
        nullif(trim(email), '') as email,
        nullif(trim(phone), '') as phone,
        -- ZIP is an identifier; keep zero-padded text (Boston 02108).
        lpad(cast(cast(zip as integer) as varchar), 5, '0') as zip_code,
        trim(city) as city,
        upper(trim(state)) as state_code,
        {{ titlecase('loyalty_tier') }} as loyalty_tier,
        cast(signup_date as date) as signup_date
    from source

)

select * from renamed
