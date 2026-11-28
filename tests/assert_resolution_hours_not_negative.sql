-- CUSTOM SQL TEST (business rule): a ticket cannot be closed before it was opened.
-- WHY: resolution time = closed_at - opened_at is CloudDesk's key support SLA metric.
-- WHAT BREAKS: a negative value would pull the average resolution time down and make
-- the support team look faster than it really is. Any row returned = test fails.
select *
from {{ ref('fct_tickets') }}
where resolution_hours < 0
