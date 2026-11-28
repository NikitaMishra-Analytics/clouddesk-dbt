# CloudDesk dbt project (ALY 6600 Mini-Project 2)

Three-layer ELT project on BigQuery: 01_staging -> 02_intermediate -> 03_marts, plus an SCD Type 2 snapshot.

- **Sources:** raw CloudDesk tables in the `clouddesk_raw` dataset (accounts, subscriptions, users, tickets)
- **Staging:** `stg_accounts`, `stg_subscriptions`, `stg_users`, `stg_tickets` (views, in models/01_staging)
- **Intermediate:** `int_tickets_enriched`, `int_account_summary` (views)
- **Marts:** `fct_tickets`, `dim_account`, `dim_date` (tables)
- **Snapshot:** `snap_subscriptions` (timestamp strategy on `updated_at`)

Run order: `dbt run` -> `dbt snapshot` -> `dbt test`
