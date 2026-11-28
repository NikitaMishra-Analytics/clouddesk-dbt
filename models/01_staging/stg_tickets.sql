with source as (

    select * from {{ source('clouddesk', 'tickets') }}

),

cleaned as (

    select
        cast(ticket_id as int64)                       as ticket_id,
        cast(account_id as int64)                      as account_id,
        safe_cast(opened_at as timestamp)              as opened_at,
        safe_cast(closed_at as timestamp)              as closed_at,
        lower(trim(cast(priority as string)))          as priority,
        trim(cast(category as string))                 as category,
        lower(trim(cast(status as string)))            as ticket_status,
        closed_at is not null                          as is_closed,
        safe_cast(updated_at as timestamp)             as updated_at
    from source

)

select * from cleaned
