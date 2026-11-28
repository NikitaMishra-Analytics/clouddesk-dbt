select
    account_id,
    company_name,
    industry,
    region,
    signup_date,
    subscription_count,
    active_subscription_count,
    active_mrr,
    active_seats,
    user_count,
    admin_user_count,
    active_unknown_mrr_count,
    active_unknown_mrr_count > 0       as has_incomplete_mrr,
    active_subscription_count > 0      as is_active_customer
from {{ ref('int_account_summary') }}
