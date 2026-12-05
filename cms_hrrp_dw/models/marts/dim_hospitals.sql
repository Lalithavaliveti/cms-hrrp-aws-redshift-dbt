{{ config(materialized='table') }}

SELECT DISTINCT
    TRIM(facility_id) AS hospital_id,
    INITCAP(TRIM(facility_name)) AS hospital_name,
    UPPER(TRIM(state)) AS state_abbr
FROM {{ source('raw_cms', 'cms_hrrp') }}
WHERE facility_id IS NOT NULL
