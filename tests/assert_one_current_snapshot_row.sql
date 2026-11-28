-- CUSTOM SQL TEST: each subscription must have exactly one current version in the snapshot.
-- WHAT BREAKS: two rows with dbt_valid_to null for one subscription_id would double that
-- subscription's MRR in any current-state query against snap_subscriptions.
select subscription_id, count(*) as current_rows
from {{ ref('snap_subscriptions') }}
where dbt_valid_to is null
group by subscription_id
having count(*) > 1
