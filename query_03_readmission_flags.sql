-- Query 3: 30-Day Readmission Identification
-- Uses LAG window function to compare each admission against the patient's
-- previous discharge date and flag readmissions within 30 days

WITH ranked_admissions AS (
    SELECT
        patient_id,
        admission_id,
        admit_date,
        discharge_date,
        LAG(discharge_date) OVER (PARTITION BY patient_id ORDER BY admit_date) AS prev_discharge_date
    FROM admissions
)
SELECT
    patient_id,
    admission_id,
    admit_date,
    discharge_date,
    prev_discharge_date,
    (admit_date - prev_discharge_date)                          AS days_since_last_discharge,
    CASE
        WHEN (admit_date - prev_discharge_date) <= 30 THEN 'Yes'
        ELSE 'No'
    END                                                         AS is_30day_readmission
FROM ranked_admissions
WHERE prev_discharge_date IS NOT NULL
ORDER BY patient_id, admit_date;
