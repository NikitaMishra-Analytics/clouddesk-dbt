with accounts as (

    select * from {{ ref('stg_accounts') }}

),

subscriptions as (

    select
        account_id,
        count(*)                                                          as subscription_count,
        countif(subscription_status = 'active')                           as active_subscription_count,
        sum(case when subscription_status = 'active' then mrr end)        as active_mrr,
        sum(case when subscription_status = 'active' then seats end)      as active_seats,
        -- active subscriptions whose MRR is unknown (99999 placeholder nulled in staging)
        countif(subscription_status = 'active' and is_mrr_outlier)        as active_unknown_mrr_count
    from {{ ref('stg_subscriptions') }}
    group by account_id

),

users as (

    select
        account_id,
        count(*)                                  as user_count,
        countif(user_role = 'admin')              as admin_user_count
    from {{ ref('stg_users') }}
    group by account_id

)

select
    accounts.account_id,
    accounts.company_name,
    accounts.industry,
    accounts.region,
    accounts.signup_date,
    coalesce(subscriptions.subscription_count, 0)          as subscription_count,
    coalesce(subscriptions.active_subscription_count, 0)   as active_subscription_count,
    coalesce(subscriptions.active_mrr, 0)                  as active_mrr,
    coalesce(subscriptions.active_seats, 0)                as active_seats,
    coalesce(subscriptions.active_unknown_mrr_count, 0)    as active_unknown_mrr_count,
    coalesce(users.user_count, 0)                          as user_count,
    coalesce(users.admin_user_count, 0)                    as admin_user_count
from accounts
left join subscriptions
    on accounts.account_id = subscriptions.account_id
left join users
    on accounts.account_id = users.account_id
