with source as (

    select * from {{ ref('raw_customers') }}

),

renamed as (

    select
        id as customer_id,
        first_name,
        last_name,
        lower(
            concat(first_name, '.', replace(last_name, '.', ''), '@jaffle-shop.example')
        ) as email

    from source

)

select * from renamed
