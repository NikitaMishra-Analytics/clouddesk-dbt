with tickets as (

    select * from {{ ref('stg_tickets') }}

),

accounts as (

    select * from {{ ref('stg_accounts') }}

)

select
    tickets.ticket_id,
    tickets.account_id,
    tickets.priority,
    tickets.category,
    tickets.ticket_status,
    tickets.is_closed,
    tickets.opened_at,
    tickets.closed_at,
    date(tickets.opened_at)                                        as opened_date,
    date(tickets.closed_at)                                        as closed_date,
    timestamp_diff(tickets.closed_at, tickets.opened_at, minute) / 60.0 as resolution_hours,
    -- account age when the ticket was raised; needs the account's signup date, so it
    -- cannot be derived in staging
    date_diff(date(tickets.opened_at), accounts.signup_date, day)  as account_age_days_at_open,
    date_diff(date(tickets.opened_at), accounts.signup_date, day) between 0 and 90
                                                                   as is_onboarding_ticket
from tickets
left join accounts
    on tickets.account_id = accounts.account_id
