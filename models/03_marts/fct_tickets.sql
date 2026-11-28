-- Grain: one row per support ticket
select
    ticket_id,
    account_id,
    cast(format_date('%Y%m%d', opened_date) as int64)   as opened_date_key,
    cast(format_date('%Y%m%d', closed_date) as int64)   as closed_date_key,
    opened_at,
    closed_at,
    priority,
    category,
    ticket_status,
    is_closed,
    account_age_days_at_open,
    is_onboarding_ticket,
    resolution_hours
from {{ ref('int_tickets_enriched') }}
