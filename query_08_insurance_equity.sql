-- Query 8: Readmission Rate by Insurance Type (Health Equity Analysis)
-- Examines whether insurance coverage correlates with readmission risk.
-- Uninsured and Medicaid patients often face gaps in follow-up care
-- that can drive higher readmission rates in real clinical settings.

WITH ranked AS (
    SELECT
        a.admission_id,
        a.patient_id,
        a.admit_date,
        p.insurance_type,
        LAG(a.discharge_date) OVER (PARTITION BY a.patient_id ORDER BY a.admit_date) AS prev_discharge_date
    FROM admissions a
    JOIN patients p ON a.patient_id = p.patient_id
)
SELECT
    insurance_type,
    COUNT(*)                                                                                        AS total_admissions,
    SUM(CASE WHEN (admit_date - prev_discharge_date) BETWEEN 1 AND 30 THEN 1 ELSE 0 END)          AS readmissions_30day,
    ROUND(100.0 * SUM(CASE WHEN (admit_date - prev_discharge_date) BETWEEN 1 AND 30 THEN 1 ELSE 0 END) / COUNT(*)::NUMERIC, 1) AS readmission_rate_pct
FROM ranked
WHERE prev_discharge_date IS NOT NULL
GROUP BY insurance_type
ORDER BY readmission_rate_pct DESC;
