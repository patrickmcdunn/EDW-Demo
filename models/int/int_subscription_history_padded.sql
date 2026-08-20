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
        cast(date_day as date) as date_day
    from (
        {{ dbt_utils.date_spine(
            datepart="day",
            start_date="(select cast(start_date as string) from get_start_date)",
            end_date="date_add(current_date(), interval 1 day)"
        ) }}
    )
)

select * from date_spine