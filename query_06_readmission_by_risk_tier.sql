-- Query 6: 30-Day Readmission Rate by Charlson Risk Tier
-- Connects comorbidity burden to readmission outcomes.
-- In real clinical data, higher Charlson scores correlate with higher readmission rates.
-- The inverse pattern here reflects the synthetic nature of the dataset.

WITH charlson AS (
    SELECT
        a.admission_id,
        a.patient_id,
        a.admit_date,
        a.discharge_date,
        SUM(CASE
            WHEN d.icd10_code LIKE 'I10%' THEN 1
            WHEN d.icd10_code LIKE 'E11%' THEN 1
            WHEN d.icd10_code LIKE 'I50%' THEN 2
            WHEN d.icd10_code LIKE 'J44%' THEN 1
            WHEN d.icd10_code LIKE 'N18%' THEN 2
            WHEN d.icd10_code LIKE 'I25%' THEN 1
            WHEN d.icd10_code LIKE 'I63%' THEN 2
            WHEN d.icd10_code LIKE 'A41%' THEN 2
            ELSE 0
        END) AS charlson_score
    FROM admissions a
    JOIN diagnoses d ON a.admission_id = d.admission_id
    GROUP BY a.admission_id, a.patient_id, a.admit_date, a.discharge_date
),
ranked AS (
    SELECT
        admission_id,
        patient_id,
        admit_date,
        charlson_score,
        CASE
            WHEN charlson_score = 0              THEN '0 - Low'
            WHEN charlson_score BETWEEN 1 AND 2  THEN '1-2 - Moderate'
            WHEN charlson_score BETWEEN 3 AND 4  THEN '3-4 - High'
            ELSE '5+ - Very High'
        END AS risk_tier,
        LAG(discharge_date) OVER (PARTITION BY patient_id ORDER BY admit_date) AS prev_discharge_date
    FROM charlson
)
SELECT
    risk_tier,
    COUNT(*)                                                                                        AS total_admissions,
    SUM(CASE WHEN (admit_date - prev_discharge_date) BETWEEN 1 AND 30 THEN 1 ELSE 0 END)          AS readmissions_30day,
    ROUND(100.0 * SUM(CASE WHEN (admit_date - prev_discharge_date) BETWEEN 1 AND 30 THEN 1 ELSE 0 END) / COUNT(*)::NUMERIC, 1) AS readmission_rate_pct
FROM ranked
WHERE prev_discharge_date IS NOT NULL
GROUP BY risk_tier
ORDER BY readmission_rate_pct DESC;
