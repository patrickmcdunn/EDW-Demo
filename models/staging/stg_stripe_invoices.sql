with

raw_invoices as (
    select * from {{ source('raw_data', 'invoices') }}
)

,
cast_columns as (
    select
        cast(id as string) as invoice_id,
        cast(customer_id as string) as customer_id,
        cast(subscription_id as string) as subscription_id,
        cast(amount_paid as int64) as amount_paid,
        status,
        timestamp_seconds(cast(created as int64)) as created_datetime
    from raw_invoices
)

select * from cast_columns