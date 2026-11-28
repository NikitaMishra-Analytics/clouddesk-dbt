-- CUSTOM SQL TEST: every subscription in staging must be counted in exactly one dim_account row.
-- WHAT BREAKS: an orphan account_id is silently dropped by the left join from accounts in
-- int_account_summary, so sum(dim_account.subscription_count) falls below 70 and the
-- dropped rows' MRR disappears from active_mrr.
with staged as (select count(*) as n from {{ ref('stg_subscriptions') }}),
rolled as (select sum(subscription_count) as n from {{ ref('dim_account') }})
select staged.n as staged_n, rolled.n as rolled_n
from staged cross join rolled
where staged.n != rolled.n
