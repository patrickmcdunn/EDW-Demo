with

    raw_app_usage_events as (
        select * from {{ source("raw_data", "app_usage_events") }}
    ),

    cast_columns as (
        select
            cast(id as string) as usage_event_id,
            cast(user_id as string) as user_id,
            cast(company_id as string) as company_id,
            event_name,
            cast(timestamp as timestamp) as usage_event_timestamp
        from raw_app_usage_events
    ),

    de_dup as (
        select
            *,
            row_number() over (
                partition by usage_event_id order by usage_event_timestamp
            ) as row_num
        from cast_columns
    )

select *
from de_dup
where row_num = 1
