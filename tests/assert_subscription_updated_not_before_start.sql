{{ config(severity='warn') }}
-- CUSTOM SQL TEST (business rule): a subscription cannot be updated before it started.
-- WHY: 8 of 70 raw subscriptions have updated_at earlier than started_at, so updated_at
-- cannot be trusted to move forward when a row changes.
-- WHAT BREAKS: under the timestamp strategy, a plan or seat change on such a row would
-- never open a new version in snap_subscriptions, so the change would be lost from history.
-- This is why the snapshot uses the check strategy. Expected result: WARN with 8 rows.
select subscription_id, started_date, updated_at
from {{ ref('stg_subscriptions') }}
where date(updated_at) < started_date
