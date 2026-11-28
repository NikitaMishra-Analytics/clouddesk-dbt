# CloudDesk dbt Project (ALY 6600 Mini-Project 2)

A three-layer ELT project built with dbt on Google BigQuery for CloudDesk, a B2B SaaS company. Raw account, subscription, user and support ticket data is cleaned, joined and modelled into a star schema, with an SCD Type 2 snapshot and 44 annotated data tests.

## Project structure

| Layer | Models | Materialized as | Purpose |
|---|---|---|---|
| Sources | `accounts`, `subscriptions`, `users`, `tickets` | Raw tables | Raw CSV data in the `clouddesk_raw` BigQuery dataset |
| `models/01_staging` | `stg_accounts`, `stg_subscriptions`, `stg_users`, `stg_tickets` | View | Clean, rename and type-cast one source table each, using `source()` |
| `models/02_intermediate` | `int_tickets_enriched`, `int_account_summary` | View | Join tickets to accounts; roll up subscriptions and users per account, using `ref()` |
| `models/03_marts` | `fct_tickets`, `dim_account`, `dim_date` | Table | Fact table (grain: one ticket) and two dimensions, using `ref()` |
| `snapshots` | `snap_subscriptions` | Snapshot | SCD Type 2 history of subscriptions |

No table names are hardcoded: staging reads raw tables with `source()`, and every other model uses `ref()`.

## Data quality fixes in staging

- Status, priority and role values lower-cased (for example `Active` to `active`, `URGENT` to `urgent`)
- 17 placeholder MRR values of `99999` set to null and flagged with `is_mrr_outlier`
- Blank industry and region values filled with `Unknown`
- `closed_at` kept null for open tickets, since they have not been closed

## Snapshot

`snap_subscriptions` uses the **timestamp** strategy on `updated_at`, with `subscription_id` as the unique key. When a subscription changes, dbt closes the old row (`dbt_valid_to`) and adds a new current row, so the history of plan, seat and MRR changes is kept.

## Tests

44 tests, all passing:

- **unique** and **not_null** on primary keys in every layer
- **accepted_values** on cleaned status, priority and role columns
- **relationships** from tickets, users and subscriptions to accounts, and from the fact table to both dimensions
- **Custom SQL tests** in `tests/`:
  - `assert_resolution_hours_not_negative`: a ticket cannot be closed before it was opened
  - `assert_no_mrr_outliers`: no `99999` placeholder MRR survives staging

Each test is annotated in the YAML and SQL files with why it matters and what would break downstream if it failed.

## How to run

1. Load the four CSV files into a BigQuery dataset named `clouddesk_raw` as `mp2_accounts`, `mp2_subscriptions`, `mp2_users` and `mp2_tickets`.
2. Add a `clouddesk` profile to `~/.dbt/profiles.yml` that points to your BigQuery project.
3. Run, in this order: `dbt run`, then `dbt snapshot`, then `dbt test`.
4. View the documentation and lineage graph with `dbt docs generate` and `dbt docs serve`.

**Note:** on the free BigQuery sandbox, `dbt snapshot` can only create the snapshot table on its first run. Later runs need the MERGE statement, which requires a billing-enabled project.
