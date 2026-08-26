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
)

select * from date_spine