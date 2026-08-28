with

raw_customers as (
    select * from {{ source('raw_data', 'customers') }}
),

extracted as (
    select
        id as customer_id,
        email,
        created,
        
        -- Extract company_id from the metadata JSON blob
        json_value(metadata, '$.company_id') as raw_company_id
        
    from raw_customers
),

final as (
    select
        -- ids & keys
        cast(customer_id as string) as customer_id,
        cast(raw_company_id as string) as company_id,
        
        -- attributes
        email,
        
        -- timestamp casting from unix epoch
        timestamp_seconds(cast(created as int64)) as created_datetime
        
    from extracted
)

select * from final