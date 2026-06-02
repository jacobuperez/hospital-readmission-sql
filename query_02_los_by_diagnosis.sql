-- Query 2: Admission Volume and Average Length of Stay by Primary Diagnosis
-- Shows which conditions drive the most admissions and longest hospital stays

SELECT
    a.primary_diagnosis,
    d.icd10_desc,
    COUNT(*)                                                          AS total_admissions,
    ROUND(AVG(a.discharge_date - a.admit_date)::NUMERIC, 0)          AS avg_length_of_stay_days,
    ROUND(AVG(a.discharge_date - a.admit_date)::NUMERIC, 0) * COUNT(*) AS total_patient_days
FROM admissions a
JOIN diagnoses d
    ON a.admission_id = d.admission_id
    AND d.diagnosis_rank = 1
GROUP BY a.primary_diagnosis, d.icd10_desc
ORDER BY total_admissions DESC;
