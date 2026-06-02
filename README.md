# 30-Day Hospital Readmission Risk Analysis

A clinical cohort analysis built in PostgreSQL. The project models a 500-patient hospital dataset across 1,200 admissions and uses SQL to identify readmission risk patterns by diagnosis, comorbidity burden, discharge disposition, and insurance type.

---

## Project Overview

Hospital readmission within 30 days is a widely used quality metric in healthcare. High readmission rates signal gaps in care coordination and are a primary cost driver for health systems. This project constructs a synthetic but clinically realistic patient dataset and applies a series of analytical SQL queries to surface actionable patterns — the same kind of analysis used in real outcomes research.

---

## Database Schema

Five relational tables:

| Table | Description |
|---|---|
| `patients` | One row per patient — demographics, insurance type |
| `admissions` | Each hospital visit: admit/discharge dates, diagnosis, disposition |
| `diagnoses` | All ICD-10 codes per admission (primary + comorbidities) |
| `labs` | Key lab values drawn during each admission |
| `medications` | Drugs administered during each admission |

---

## Analytical Queries

| Query | Description | Key Technique |
|---|---|---|
| 01 - Demographics | Cohort breakdown by sex, race, insurance, and average age | `GROUP BY`, `AGE()` |
| 02 - Length of Stay | Average LOS and total patient-days by primary diagnosis | Aggregation, computed columns |
| 03 - Readmission Flags | Identifies which admissions are 30-day readmissions | `LAG()` window function |
| 04 - Readmission by Diagnosis | Readmission rate per condition | CTE, window function, rate calculation |
| 05 - Charlson Score | Simplified Charlson Comorbidity Index weighted scoring | `CASE` scoring, `SUM()`, risk tier bucketing |
| 06 - Risk Tier vs Readmission | Whether higher comorbidity burden predicts readmission | Chained CTEs, `LAG()` |
| 07 - Discharge Disposition | Readmission rate by where the patient went after discharge | Window function, `GROUP BY` |
| 08 - Insurance Equity | Whether insurance type correlates with readmission risk | Multi-table join, rate calculation |

---

## Key Concepts Demonstrated

- **Window functions** — `LAG()` partitioned by patient to compute days since prior discharge across a rolling admission history
- **Charlson Comorbidity Index** — a clinically validated scoring system that weights conditions by their impact on mortality; implemented via conditional `CASE` logic in SQL
- **Health equity analysis** — stratifying outcomes by insurance type to surface potential disparities in follow-up care access
- **Chained CTEs** — multi-step analytical pipelines that build readmission flags, scores, and risk tiers in a readable, modular way

---

## Setup

**Requirements:** PostgreSQL 13+, Python 3.8+ with `psycopg2`

```bash
# 1. Create the database
createdb emanate_analysis

# 2. Load the schema
psql -d emanate_analysis -f schema.sql

# 3. Set your Postgres password in generate_data.py, then run:
python generate_data.py

# 4. Run any query
psql -d emanate_analysis -f query_04_readmission_by_diagnosis.sql
```

---

## Dataset

- 500 synthetic patients, ages 18–78
- 1,200 admissions (2022–2023), weighted toward Emergency admissions
- ICD-10 codes drawn from common Charlson comorbidity categories
- Insurance distribution reflects a Medicare-heavy population (realistic for this age range)
- All data is randomly generated with `seed=42` for reproducibility

---

*Built as a portfolio project demonstrating applied SQL for clinical data analysis.*
