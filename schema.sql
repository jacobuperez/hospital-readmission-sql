-- ============================================================
-- Emanate Biostats SQL Project
-- 30-Day Hospital Readmission Risk Analysis
-- ============================================================

-- Patients: one row per person
CREATE TABLE patients (
    patient_id      SERIAL PRIMARY KEY,
    date_of_birth   DATE NOT NULL,
    sex             VARCHAR(1) NOT NULL CHECK (sex IN ('M', 'F')),
    race            VARCHAR(50),
    insurance_type  VARCHAR(50)
);

-- Admissions: each hospital visit for a patient
CREATE TABLE admissions (
    admission_id        SERIAL PRIMARY KEY,
    patient_id          INTEGER NOT NULL REFERENCES patients(patient_id),
    admit_date          DATE NOT NULL,
    discharge_date      DATE NOT NULL,
    admission_type      VARCHAR(50),   -- Emergency, Elective, Urgent
    discharge_disposition VARCHAR(50), -- Home, SNF, Expired, AMA
    primary_diagnosis   VARCHAR(10)    -- ICD-10 code
);

-- Diagnoses: all ICD-10 codes recorded per admission (comorbidities)
CREATE TABLE diagnoses (
    diagnosis_id    SERIAL PRIMARY KEY,
    admission_id    INTEGER NOT NULL REFERENCES admissions(admission_id),
    icd10_code      VARCHAR(10) NOT NULL,
    icd10_desc      VARCHAR(200),
    diagnosis_rank  INTEGER  -- 1 = primary, 2+ = secondary
);

-- Lab results: key labs drawn during admission
CREATE TABLE labs (
    lab_id          SERIAL PRIMARY KEY,
    admission_id    INTEGER NOT NULL REFERENCES admissions(admission_id),
    lab_name        VARCHAR(100) NOT NULL,
    lab_value       NUMERIC(10, 2),
    lab_unit        VARCHAR(20),
    collected_date  DATE NOT NULL
);

-- Medications: drugs administered during admission
CREATE TABLE medications (
    medication_id   SERIAL PRIMARY KEY,
    admission_id    INTEGER NOT NULL REFERENCES admissions(admission_id),
    drug_name       VARCHAR(100) NOT NULL,
    drug_class      VARCHAR(100),
    start_date      DATE NOT NULL,
    end_date        DATE
);
