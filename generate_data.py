import random
import datetime
import psycopg2

# --- Connection ---
conn = psycopg2.connect(
    dbname="emanate_analysis",
    user="postgres",
    password="your_postgres_password",   # <-- change this to your postgres password
    host="localhost",
    port=5432
)
cur = conn.cursor()

random.seed(42)

# --- Reference data ---
races = ["White", "Black or African American", "Hispanic or Latino", "Asian", "Other"]
insurance = ["Medicare", "Medicaid", "Private", "Uninsured"]
admission_types = ["Emergency", "Elective", "Urgent"]
dispositions = ["Home", "SNF", "Expired", "AMA", "Home Health"]

# ICD-10 codes for common comorbidities (Charlson index components)
comorbidities = [
    ("I10",   "Essential hypertension"),
    ("E11.9", "Type 2 diabetes without complications"),
    ("I50.9", "Heart failure, unspecified"),
    ("J44.1", "COPD with acute exacerbation"),
    ("N18.3", "Chronic kidney disease, stage 3"),
    ("I25.10","Atherosclerotic heart disease"),
    ("F32.9", "Major depressive disorder"),
    ("E78.5", "Hyperlipidemia"),
    ("J18.9", "Pneumonia, unspecified"),
    ("I63.9", "Cerebral infarction, unspecified"),
]

# Primary diagnosis codes (reason for admission)
primary_dx = [
    ("I50.9", "Heart failure, unspecified"),
    ("J18.9", "Pneumonia, unspecified"),
    ("J44.1", "COPD with acute exacerbation"),
    ("N18.5", "Chronic kidney disease, stage 5"),
    ("I21.9", "Acute myocardial infarction"),
    ("E11.65","Type 2 diabetes with hyperglycemia"),
    ("I63.9", "Cerebral infarction, unspecified"),
    ("A41.9", "Sepsis, unspecified"),
]

lab_tests = [
    ("Hemoglobin",      "g/dL",  7.0,  17.0),
    ("Creatinine",      "mg/dL", 0.5,  10.0),
    ("Sodium",          "mEq/L", 128.0, 148.0),
    ("BUN",             "mg/dL", 8.0,  80.0),
    ("WBC",             "K/uL",  2.0,  25.0),
    ("Glucose",         "mg/dL", 60.0, 400.0),
    ("BNP",             "pg/mL", 50.0, 5000.0),
]

drug_classes = [
    ("Lisinopril",    "ACE Inhibitor"),
    ("Metoprolol",    "Beta Blocker"),
    ("Furosemide",    "Loop Diuretic"),
    ("Atorvastatin",  "Statin"),
    ("Aspirin",       "Antiplatelet"),
    ("Insulin",       "Antidiabetic"),
    ("Azithromycin",  "Antibiotic"),
    ("Vancomycin",    "Antibiotic"),
    ("Heparin",       "Anticoagulant"),
    ("Albuterol",     "Bronchodilator"),
]

# --- Generate patients ---
NUM_PATIENTS = 500
patient_ids = []

for _ in range(NUM_PATIENTS):
    dob = datetime.date(1935, 1, 1) + datetime.timedelta(days=random.randint(0, 365 * 60))
    sex = random.choice(["M", "F"])
    race = random.choices(races, weights=[60, 15, 12, 8, 5])[0]
    ins = random.choices(insurance, weights=[40, 20, 30, 10])[0]
    cur.execute(
        "INSERT INTO patients (date_of_birth, sex, race, insurance_type) VALUES (%s,%s,%s,%s) RETURNING patient_id",
        (dob, sex, race, ins)
    )
    patient_ids.append(cur.fetchone()[0])

conn.commit()
print(f"Inserted {NUM_PATIENTS} patients")

# --- Generate admissions + related data ---
NUM_ADMISSIONS = 1200
admission_ids = []

for _ in range(NUM_ADMISSIONS):
    patient_id = random.choice(patient_ids)
    admit = datetime.date(2022, 1, 1) + datetime.timedelta(days=random.randint(0, 730))
    los = random.randint(1, 20)  # length of stay in days
    discharge = admit + datetime.timedelta(days=los)
    adm_type = random.choices(admission_types, weights=[55, 30, 15])[0]
    disp = random.choices(dispositions, weights=[50, 20, 5, 5, 20])[0]
    dx_code, dx_desc = random.choice(primary_dx)

    cur.execute(
        """INSERT INTO admissions
           (patient_id, admit_date, discharge_date, admission_type, discharge_disposition, primary_diagnosis)
           VALUES (%s,%s,%s,%s,%s,%s) RETURNING admission_id""",
        (patient_id, admit, discharge, adm_type, disp, dx_code)
    )
    adm_id = cur.fetchone()[0]
    admission_ids.append((adm_id, patient_id, admit, discharge))

    # --- Diagnoses (1 primary + 1-5 comorbidities) ---
    cur.execute(
        "INSERT INTO diagnoses (admission_id, icd10_code, icd10_desc, diagnosis_rank) VALUES (%s,%s,%s,%s)",
        (adm_id, dx_code, dx_desc, 1)
    )
    num_comorbid = random.randint(1, 5)
    sampled = random.sample(comorbidities, num_comorbid)
    for rank, (code, desc) in enumerate(sampled, start=2):
        cur.execute(
            "INSERT INTO diagnoses (admission_id, icd10_code, icd10_desc, diagnosis_rank) VALUES (%s,%s,%s,%s)",
            (adm_id, code, desc, rank)
        )

    # --- Labs (3-6 results per admission) ---
    num_labs = random.randint(3, 6)
    for lab_name, unit, lo, hi in random.sample(lab_tests, num_labs):
        val = round(random.uniform(lo, hi), 2)
        collected = admit + datetime.timedelta(days=random.randint(0, los))
        cur.execute(
            "INSERT INTO labs (admission_id, lab_name, lab_value, lab_unit, collected_date) VALUES (%s,%s,%s,%s,%s)",
            (adm_id, lab_name, val, unit, collected)
        )

    # --- Medications (2-5 per admission) ---
    num_meds = random.randint(2, 5)
    for drug, drug_class in random.sample(drug_classes, num_meds):
        start = admit
        end = discharge if random.random() > 0.1 else None
        cur.execute(
            "INSERT INTO medications (admission_id, drug_name, drug_class, start_date, end_date) VALUES (%s,%s,%s,%s,%s)",
            (adm_id, drug, drug_class, start, end)
        )

conn.commit()
print(f"Inserted {NUM_ADMISSIONS} admissions with diagnoses, labs, and medications")
cur.close()
conn.close()
print("Done!")
