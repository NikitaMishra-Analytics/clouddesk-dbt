{{ config(severity='warn') }}
-- CUSTOM SQL TEST (business rule): a customer cannot raise a ticket before signing up.
-- WHY: 6 tickets from 3 accounts are opened before the account's signup_date.
-- WHAT BREAKS: fct_tickets.account_age_days_at_open is negative for these tickets, and
-- they are excluded from is_onboarding_ticket, so onboarding ticket counts are understated.
-- Severity is warn: the data is kept but the conflict stays visible. Expected: WARN with 6 rows.
select ticket_id, account_id, opened_at, account_age_days_at_open
from {{ ref('fct_tickets') }}
where account_age_days_at_open < 0
