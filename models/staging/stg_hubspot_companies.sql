with

raw_companies as (
    select * from {{ source('raw_data', 'companies') }}
),

extracted as (
    select
        cast(id as string) as company_id,
        createdAt as created_at,
        json_value(properties, '$.name') as company_name
    from raw_companies
)

select * from extracted