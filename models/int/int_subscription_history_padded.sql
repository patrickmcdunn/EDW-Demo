with

stg_subscriptions as (
    select * from {{ ref('stg_stripe_subscriptions') }}
),

get_start_date as (
    select 
        greatest(
            date_trunc(min(current_period_started_at), YEAR),
            cast('2020-01-01' as timestamp)
        ) as start_date
    from stg_subscriptions
),

date_spine as (
    select 
        date_day
    from get_start_date,
    unnest(
        generate_date_array(
            cast(start_date as date),
            current_date(),
            interval 1 day
        )
    ) as date_day
),

padded_subscriptions as (
    select 
        date_spine.date_day,
        stg_subscriptions.subscription_id as stripe_subscription_id,
        stg_subscriptions.customer_id as stripe_customer_id,
        stg_subscriptions.status as subscription_status,
        stg_subscriptions.plan_id,
        stg_subscriptions.plan_mrr,
        stg_subscriptions.current_period_started_at,
        stg_subscriptions.canceled_at,
    from date_spine
    inner join stg_subscriptions
        on date_spine.date_day >= cast(stg_subscriptions.current_period_started_at as date)
        and date_spine.date_day <= coalesce( cast(stg_subscriptions.canceled_at as date), current_date())
)

select * from padded_subscriptions