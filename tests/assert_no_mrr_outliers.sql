-- CUSTOM SQL TEST (business rule): MRR must be a real price, not the 99999 placeholder.
-- WHY: 17 raw subscriptions carry mrr = 99999, far above any real plan price (max 4999).
-- WHAT BREAKS: if one survived staging, active_mrr in dim_account would be inflated by
-- about 100k per row and every revenue number would be wrong. Any row returned = fail.
select *
from {{ ref('stg_subscriptions') }}
where mrr >= 99999
