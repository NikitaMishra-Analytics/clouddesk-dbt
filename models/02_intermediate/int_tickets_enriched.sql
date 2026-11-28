with tickets as (

    select * from {{ ref('stg_tickets') }}

),

accounts as (

    select * from {{ ref('stg_accounts') }}

)

select
    tickets.ticket_id,
    tickets.account_id,
    accounts.company_name,
    accounts.industry,
    accounts.region,
    tickets.priority,
    tickets.category,
    tickets.ticket_status,
    tickets.is_closed,
    tickets.opened_at,
    tickets.closed_at,
    date(tickets.opened_at)                                        as opened_date,
    date(tickets.closed_at)                                        as closed_date,
    timestamp_diff(tickets.closed_at, tickets.opened_at, minute) / 60.0 as resolution_hours
from tickets
left join accounts
    on tickets.account_id = accounts.account_id
