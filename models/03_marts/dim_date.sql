with bounds as (

    -- starts at the earliest account signup (2022) rather than the first ticket (2024),
    -- so the calendar can also serve dim_account.signup_date
    select
        least(
            (select min(opened_date) from {{ ref('int_tickets_enriched') }}),
            (select min(signup_date) from {{ ref('int_account_summary') }})
        )                                                                   as min_date,
        (select max(coalesce(closed_date, opened_date))
           from {{ ref('int_tickets_enriched') }})                          as max_date

),

date_spine as (

    select date_day
    from bounds,
    unnest(generate_date_array(min_date, max_date)) as date_day

)

select
    cast(format_date('%Y%m%d', date_day) as int64)   as date_key,
    date_day,
    extract(year from date_day)                      as year,
    extract(quarter from date_day)                   as quarter,
    extract(month from date_day)                     as month,
    format_date('%B', date_day)                      as month_name,
    extract(dayofweek from date_day)                 as day_of_week,
    format_date('%A', date_day)                      as day_name,
    extract(dayofweek from date_day) in (1, 7)       as is_weekend
from date_spine
