with source as (

    select * from {{ source('clouddesk', 'subscriptions') }}

),

cleaned as (

    select
        cast(subscription_id as int64)                 as subscription_id,
        cast(account_id as int64)                      as account_id,
        trim(cast(plan as string))                     as plan_name,
        cast(seats as int64)                           as seats,
        -- 99999 is a placeholder/outlier value, not a real MRR: null it out and flag it
        case
            when cast(mrr as int64) >= 99999 then null
            else cast(mrr as int64)
        end                                            as mrr,
        cast(mrr as int64) >= 99999                    as is_mrr_outlier,
        lower(trim(cast(status as string)))            as subscription_status,
        safe_cast(started_at as date)                  as started_date,
        safe_cast(updated_at as timestamp)             as updated_at
    from source

)

select * from cleaned
