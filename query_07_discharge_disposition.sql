-- Query 7: Readmission Rate by Discharge Disposition
-- Discharge disposition (where a patient goes after leaving the hospital)
-- is a major predictor of readmission risk in clinical research.
-- SNF = Skilled Nursing Facility

WITH ranked AS (
    SELECT
        admission_id,
        patient_id,
        admit_date,
        discharge_disposition,
        LAG(discharge_date) OVER (PARTITION BY patient_id ORDER BY admit_date) AS prev_discharge_date
    FROM admissions
)
SELECT
    discharge_disposition,
    COUNT(*)                                                                                        AS total_admissions,
    SUM(CASE WHEN (admit_date - prev_discharge_date) BETWEEN 1 AND 30 THEN 1 ELSE 0 END)          AS readmissions_30day,
    ROUND(100.0 * SUM(CASE WHEN (admit_date - prev_discharge_date) BETWEEN 1 AND 30 THEN 1 ELSE 0 END) / COUNT(*)::NUMERIC, 1) AS readmission_rate_pct
FROM ranked
WHERE prev_discharge_date IS NOT NULL
GROUP BY discharge_disposition
ORDER BY readmission_rate_pct DESC;
