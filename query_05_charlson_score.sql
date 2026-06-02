-- Query 5: Simplified Charlson Comorbidity Index Scoring
-- The Charlson Comorbidity Index is a widely used clinical scoring system
-- that assigns weights to conditions based on their impact on mortality risk.
-- Higher scores indicate greater disease burden.

WITH charlson AS (
    SELECT
        a.admission_id,
        a.patient_id,
        SUM(CASE
            WHEN d.icd10_code LIKE 'I10%'   THEN 1  -- Hypertension
            WHEN d.icd10_code LIKE 'E11%'   THEN 1  -- Diabetes
            WHEN d.icd10_code LIKE 'I50%'   THEN 2  -- Heart failure
            WHEN d.icd10_code LIKE 'J44%'   THEN 1  -- COPD
            WHEN d.icd10_code LIKE 'N18%'   THEN 2  -- Chronic kidney disease
            WHEN d.icd10_code LIKE 'I25%'   THEN 1  -- Coronary artery disease
            WHEN d.icd10_code LIKE 'I63%'   THEN 2  -- Stroke
            WHEN d.icd10_code LIKE 'A41%'   THEN 2  -- Sepsis
            ELSE 0
        END)                                        AS charlson_score
    FROM admissions a
    JOIN diagnoses d ON a.admission_id = d.admission_id
    GROUP BY a.admission_id, a.patient_id
)
SELECT
    CASE
        WHEN charlson_score = 0              THEN '0 - Low'
        WHEN charlson_score BETWEEN 1 AND 2  THEN '1-2 - Moderate'
        WHEN charlson_score BETWEEN 3 AND 4  THEN '3-4 - High'
        ELSE '5+ - Very High'
    END                                             AS risk_tier,
    COUNT(*)                                        AS admissions,
    ROUND(AVG(charlson_score)::NUMERIC, 2)          AS avg_score
FROM charlson
GROUP BY risk_tier
ORDER BY avg_score;
