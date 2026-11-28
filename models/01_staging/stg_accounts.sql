with source as (

    select * from {{ source('clouddesk', 'accounts') }}

),

cleaned as (

    select
        cast(account_id as int64)                                as account_id,
        trim(cast(company_name as string))                       as company_name,
        coalesce(nullif(trim(cast(industry as string)), ''), 'Unknown') as industry,
        coalesce(nullif(upper(trim(cast(region as string))), ''), 'Unknown') as region,
        safe_cast(signup_date as date)                           as signup_date,
        safe_cast(updated_at as timestamp)                       as updated_at
    from source

)

select * from cleaned
