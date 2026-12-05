{{ config(materialized='table') }}

SELECT DISTINCT
    MD5(TRIM(measure_name)) AS measure_id,
    TRIM(measure_name) AS measure_code,
    CASE 
        WHEN measure_name LIKE '%AMI%' THEN 'Heart Attack (Acute Myocardial Infarction)'
        WHEN measure_name LIKE '%CABG%' THEN 'Coronary Artery Bypass Graft Surgery'
        WHEN measure_name LIKE '%COPD%' THEN 'Chronic Obstructive Pulmonary Disease'
        WHEN measure_name LIKE '%HF%' THEN 'Heart Failure'
        WHEN measure_name LIKE '%HIP-KNEE%' THEN 'Elective Hip/Knee Replacement'
        WHEN measure_name LIKE '%PN%' THEN 'Pneumonia'
        ELSE TRIM(measure_name)
    END AS condition_description
FROM {{ source('raw_cms', 'cms_hrrp') }}
WHERE measure_name IS NOT NULL
