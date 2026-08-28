with 
    stg_hubspot_companies as (
        select * from {{ ref('stg_hubspot_companies') }}
    ),

    stg_stripe_customers as (
        select * from {{ ref('stg_stripe_customers') }}
    ),

    stg_app_users as (
        select * from {{ ref('stg_app_users') }}
    ),

    join_all as (
        select
            -- Consolidated primary key for the bridge
            coalesce(
                stg_hubspot_companies.company_id, 
                stg_stripe_customers.company_id, 
                stg_app_users.company_id
            ) as company_id,

            -- System-specific keys for reference
            stg_hubspot_companies.company_id as hubspot_company_id,
            stg_stripe_customers.customer_id as stripe_customer_id,
            stg_app_users.user_id as app_user_id

        from stg_hubspot_companies
        full outer join stg_stripe_customers
            on stg_hubspot_companies.company_id = stg_stripe_customers.company_id
        full outer join stg_app_users
            on coalesce(stg_hubspot_companies.company_id, stg_stripe_customers.company_id) = stg_app_users.company_id
    )

select * from join_all