-- Query 4: 30-Day Readmission Rate by Primary Diagnosis
-- Summarizes readmission flags into rates per condition
-- Diabetes (E11.65) showed the highest readmission rate in this cohort

WITH ranked_admissions AS (
    SELECT
        a.patient_id,
        a.admission_id,
        a.admit_date,
        a.discharge_date,
        a.primary_diagnosis,
        LAG(a.discharge_date) OVER (PARTITION BY a.patient_id ORDER BY a.admit_date) AS prev_discharge_date
    FROM admissions a
),
flagged AS (
    SELECT
        patient_id,
        admission_id,
        primary_diagnosis,
        CASE
            WHEN (admit_date - prev_discharge_date) BETWEEN 1 AND 30 THEN 1
            ELSE 0
        END AS is_readmission
    FROM ranked_admissions
    WHERE prev_discharge_date IS NOT NULL
)
SELECT
    f.primary_diagnosis,
    d.icd10_desc,
    COUNT(*)                                                        AS total_index_admissions,
    SUM(f.is_readmission)                                           AS readmissions_30day,
    ROUND(100.0 * SUM(f.is_readmission) / COUNT(*)::NUMERIC, 1)    AS readmission_rate_pct
FROM flagged f
JOIN diagnoses d
    ON f.admission_id = d.admission_id
    AND d.diagnosis_rank = 1
GROUP BY f.primary_diagnosis, d.icd10_desc
ORDER BY readmission_rate_pct DESC;
