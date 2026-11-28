with source as (

    select * from {{ source('clouddesk', 'users') }}

),

cleaned as (

    select
        cast(user_id as int64)                         as user_id,
        cast(account_id as int64)                      as account_id,
        lower(trim(cast(email as string)))             as email,
        lower(trim(cast(role as string)))              as user_role,
        safe_cast(created_at as date)                  as created_date,
        safe_cast(last_login as date)                  as last_login_date,
        safe_cast(updated_at as timestamp)             as updated_at
    from source

)

select * from cleaned
