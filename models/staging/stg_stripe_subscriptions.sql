with 

raw_subscriptions as (
    select * from {{ source("raw_data", "subscriptions") }}
),

extracted as (
    select
        id as subscription_id,
        customer_id,
        status,
        current_period_start,
        current_period_end,
        canceled_at,
        _airbyte_raw_id,
        _airbyte_extracted_at,
        _airbyte_meta,
        
        -- Extract JSON elements as raw strings/json using BigQuery syntax
        json_value(plan, '$.id') as raw_plan_id,
        json_value(plan, '$.mrr') as raw_plan_mrr
        
    from raw_subscriptions
),

final as (
    select
        -- ids & keys
        subscription_id,
        customer_id,
        
        -- attributes
        status,
        raw_plan_id as plan_id,
        
        -- numeric casting
        cast(raw_plan_mrr as int64) as plan_mrr,
        
        -- timestamp casting (handling bigquery unix conversions safely)
        timestamp_seconds(cast(current_period_start as int64)) as current_period_started_at,
        timestamp_seconds(cast(current_period_end as int64)) as current_period_ended_at,
        timestamp_seconds(cast(canceled_at as int64)) as canceled_at
        
    from extracted
)

select * from final