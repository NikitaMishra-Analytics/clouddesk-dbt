# CloudDesk dbt Project (ALY 6600 Mini-Project 2)

**Author:** Nikita Mishra, ALY 6600, Northeastern University

A three-layer ELT project built with dbt on Google BigQuery for CloudDesk, a B2B SaaS company. Raw account, subscription, user and support ticket data is cleaned, joined and modelled into a star schema, with an SCD Type 2 snapshot and 41 annotated data tests.

## Project structure

| Layer | Models | Materialized as | Purpose |
|---|---|---|---|
| Sources | `accounts`, `subscriptions`, `users`, `tickets` | Raw tables | Raw CSV data in the `clouddesk_raw` BigQuery dataset |
| `models/01_staging` | `stg_accounts`, `stg_subscriptions`, `stg_users`, `stg_tickets` | View | Clean, rename and type-cast one source table each, using `source()` |
| `models/02_intermediate` | `int_tickets_enriched`, `int_account_summary` | View | Derive ticket dates, resolution time and account age at open; roll up subscriptions and users per account, using `ref()` |
| `models/03_marts` | `fct_tickets`, `dim_account`, `dim_date` | Table | Fact table (grain: one ticket) and two dimensions, using `ref()` |
| `snapshots` | `snap_subscriptions` | Snapshot | SCD Type 2 history of subscriptions |

No table names are hardcoded: staging reads raw tables with `source()`, and every other model uses `ref()`. Every mart model and column is documented in `models/03_marts/_marts_models.yml` (view it with `dbt docs serve`).

## Data quality fixes in staging

- Status, priority and role values lower-cased (for example `Active` to `active`, `URGENT` to `urgent`)
- 17 placeholder MRR values of `99999` set to null and flagged with `is_mrr_outlier`; `dim_account.has_incomplete_mrr` flags accounts whose active MRR is therefore incomplete
- Blank industry values filled with `Unknown`; region `NA` (North America) kept as is
- `closed_at` kept null for open tickets, since they have not been closed

## Snapshot

`snap_subscriptions` uses the **check** strategy on `plan_name`, `seats`, `mrr` and `subscription_status`, with `subscription_id` as the unique key. The timestamp strategy was rejected because `updated_at` is unreliable: 8 of 70 subscriptions have an `updated_at` earlier than their `started_at`. When any checked column changes, dbt closes the old row (`dbt_valid_to`) and adds a new current row.

## Tests

41 tests. Expected result: `PASS=38 WARN=3 ERROR=0`.

- **unique** and **not_null** on each entity's primary key in staging, and again only where a join or rollup could duplicate rows (`int_tickets_enriched`, `int_account_summary`, `fct_tickets`, `dim_account`, `dim_date`)
- **accepted_values** on cleaned status, priority, role and region columns
- **relationships** from tickets, users and subscriptions to accounts, and from the fact table to both dimensions
- **Custom SQL tests** in `tests/`:
  - `assert_resolution_hours_not_negative`: a ticket cannot be closed before it was opened
  - `assert_subscription_rollup_reconciles`: no subscription is dropped between staging and `dim_account`
  - `assert_one_current_snapshot_row`: each subscription has exactly one current snapshot row
  - `assert_active_subscriptions_have_known_mrr` (warn, 13 rows): active subscriptions with placeholder MRR
  - `assert_subscription_updated_not_before_start` (warn, 8 rows): evidence for the check strategy
  - `assert_ticket_not_before_account_signup` (warn, 6 rows): tickets raised before the account signed up

The three warnings are expected: they flag known problems in the source data rather than errors in the pipeline. Each test is annotated in the YAML and SQL files with why it matters and what would break downstream if it failed.

## How to run

1. Load the four CSV files into a BigQuery dataset named `clouddesk_raw` as `mp2_accounts`, `mp2_subscriptions`, `mp2_users` and `mp2_tickets`.
2. Add a `clouddesk` profile to `~/.dbt/profiles.yml` that points to your BigQuery project.
3. Run, in this order: `dbt run`, then `dbt snapshot`, then `dbt test`.
4. View the documentation and lineage graph with `dbt docs generate` and `dbt docs serve`.

**Note:** on the free BigQuery sandbox, `dbt snapshot` can only create the snapshot table on its first run. Later runs need the MERGE statement, which requires a billing-enabled project, so the history-closing behaviour cannot be demonstrated in the sandbox.
