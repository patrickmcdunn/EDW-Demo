with

raw_deals as (
    select * from {{ source('raw_data', 'deals') }}
)

, clean_json as (
    select
        id as deal_id,
        trim(json_value(properties, '$.associated_company_id')) as associated_company_id,
        trim(json_value(properties, '$.dealstage')) as dealstage,
        trim(json_value(properties, '$.amount')) as amount,
        trim(json_value(properties, '$.closedate')) as closedate
    from raw_deals
)

-- , Test_unique_dealstage as (
--     select distinct dealstage
--     from clean_json
-- )

, clean_and_cast as (
    select 
        cast(associated_company_id as string) as associated_company_id,
        dealstage as raw_dealstage,
        case 
            when dealstage = "closedwon" then "Closed & Won"
            when dealstage = "closedlost" then "Closed & Lost"
            when dealstage = "appointmentscheduled" then "Appointment Scheduled"
            when dealstage = "qualifiedtobuy" then "Qualified to Buy"
            when dealstage = "presentationscheduled" then "Presentation Scheduled"
            else initcap(dealstage)
        end as dealstage,
        cast(amount as NUMERIC) as amount,
        cast(closedate as TIMESTAMP) as closedate
    from clean_json
)

select * from clean_and_cast

-- Example raw JSON
-- {
-- 	"associated_company_id": "25631219101",
-- 	"dealstage": "closedwon",
-- 	"amount": 7138,
-- 	"closedate": "2026-08-03T16:00:00Z"
-- }