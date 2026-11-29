-- CUSTOM SQL TEST: every subscription in staging must be counted exactly once in dim_account.
-- WHY: the relationships test only catches orphan account_ids. This test checks the whole
-- path from stg_subscriptions to dim_account, so it also catches rows lost or duplicated by a
-- changed join type, filter or group by in int_account_summary.
-- WHAT BREAKS: if the totals differ, sum(dim_account.subscription_count) no longer equals the
-- 70 source subscriptions, and dim_account.active_mrr is wrong by the missing or extra rows' MRR.
with staged as (select count(*) as n from {{ ref('stg_subscriptions') }}),
rolled as (select sum(subscription_count) as n from {{ ref('dim_account') }})
select staged.n as staged_n, rolled.n as rolled_n
from staged cross join rolled
where staged.n != rolled.n
