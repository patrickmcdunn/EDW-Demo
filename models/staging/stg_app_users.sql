with 

raw_app_users as (
    select * from {{ source("raw_data", "app_users") }}
),

cast_columns as (
    select
        cast(id as string) as user_id,
        cast(company_id as string) as company_id,
        cast(email as string) as user_email,
        cast(role as string) as user_role,
        cast(created_at as timestamp) as user_created_at
    from raw_app_users
),

deduplicated as (
    select
        *,
        row_number() over (
            partition by user_id 
            order by user_created_at desc
        ) as row_num
    from cast_columns
)

select
    user_id,
    company_id,
    user_email,
    user_role,
    user_created_at
from deduplicated
where row_num = 1