-- Grain: one row per customer version (SCD Type 2 from customers_snapshot).
-- Cleaning mirrors stg_customers so current attributes match staging.

with snap as (

    select * from {{ ref('customers_snapshot') }}

),

versioned as (

    select
        {{ dbt_utils.generate_surrogate_key(['customer_id', 'dbt_valid_from']) }} as customer_key,
        cast(customer_id as integer) as customer_natural_key,
        trim(first_name) as first_name,
        trim(last_name) as last_name,
        nullif(trim(email), '') as email,
        nullif(trim(phone), '') as phone,
        lpad(cast(cast(zip as integer) as varchar), 5, '0') as zip_code,
        trim(city) as city,
        upper(trim(state)) as state_code,
        {{ titlecase('loyalty_tier') }} as loyalty_tier,
        cast(signup_date as date) as signup_date,
        cast(dbt_valid_from as timestamp) as effective_ts,
        cast(coalesce(dbt_valid_to, timestamp '9999-12-31 00:00:00') as timestamp) as expiration_ts,
        cast(dbt_valid_from as date) as effective_date,
        cast(coalesce(dbt_valid_to, date '9999-12-31') as date) as expiration_date,
        case when dbt_valid_to is null then 'Y' else 'N' end as is_current
    from snap

)

select * from versioned
