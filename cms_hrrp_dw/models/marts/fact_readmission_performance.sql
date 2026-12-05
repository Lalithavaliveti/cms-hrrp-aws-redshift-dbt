{{ config(materialized='table') }}

WITH cleaned AS (
    SELECT
        TRIM(facility_id) AS hospital_id,
        MD5(TRIM(measure_name)) AS measure_id,
        CASE WHEN number_of_discharges ~ '^[0-9]+$' THEN CAST(number_of_discharges AS INT) END AS discharges,
        CASE WHEN number_of_readmissions ~ '^[0-9]+$' THEN CAST(number_of_readmissions AS INT) END AS readmissions,
        CASE WHEN excess_readmission_ratio ~ '^[0-9.]+$' THEN CAST(excess_readmission_ratio AS DECIMAL(10,4)) END AS excess_readmission_ratio,
        CASE WHEN predicted_readmission_rate ~ '^[0-9.]+$' THEN CAST(predicted_readmission_rate AS DECIMAL(10,4)) END AS predicted_rate,
        CASE WHEN expected_readmission_rate ~ '^[0-9.]+$' THEN CAST(expected_readmission_rate AS DECIMAL(10,4)) END AS expected_rate,
        TO_DATE(start_date, 'MM/DD/YYYY') AS measurement_start_date,
        TO_DATE(end_date, 'MM/DD/YYYY') AS measurement_end_date
    FROM {{ source('raw_cms', 'cms_hrrp') }}
)

SELECT
    *,
    ROUND((readmissions::FLOAT / NULLIF(discharges, 0)) * 100, 2) AS actual_readmission_pct,
    CASE 
        WHEN excess_readmission_ratio > 1.0 THEN 1 
        WHEN excess_readmission_ratio IS NOT NULL THEN 0 
        ELSE NULL 
    END AS is_penalized_hospital
FROM cleaned
WHERE hospital_id IS NOT NULL
