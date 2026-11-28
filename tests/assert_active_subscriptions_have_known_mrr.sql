{{ config(severity='warn') }}
-- CUSTOM SQL TEST (business rule): every active subscription must have a known MRR.
-- WHY: 13 of the 17 placeholder (99999) subscriptions are active, across 12 accounts.
-- WHAT BREAKS: int_account_summary.active_mrr skips null MRR, so dim_account.active_mrr
-- under-reports revenue for those 12 accounts, and 4 of them show active_mrr = 0
-- while is_active_customer = true.
-- Severity is warn: the gap is in the source data and is surfaced by
-- dim_account.has_incomplete_mrr. Expected result: WARN with 13 rows.
select subscription_id, account_id
from {{ ref('stg_subscriptions') }}
where subscription_status = 'active'
  and mrr is null
