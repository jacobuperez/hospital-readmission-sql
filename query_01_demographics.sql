-- Query 1: Patient Demographics Overview
-- Cohort breakdown by sex, race, insurance type, and average age

SELECT
    sex,
    race,
    insurance_type,
    COUNT(*)                                                         AS patient_count,
    ROUND(AVG(DATE_PART('year', AGE(date_of_birth)))::NUMERIC, 0)   AS avg_age
FROM patients
GROUP BY sex, race, insurance_type
ORDER BY patient_count DESC;
