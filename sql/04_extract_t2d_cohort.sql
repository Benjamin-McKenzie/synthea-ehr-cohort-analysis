-- 04_extract_t2d_cohort.sql
-- Extract patients with an explicitly recorded type 2 diabetes diagnosis.
-- Cohort definition: SNOMED-CT code 44054006.

CREATE TABLE t2d_cohort (
    patient_id UUID PRIMARY KEY REFERENCES patients(id),
    diagnosis_time TIMESTAMP NOT NULL,
    diagnosis_code VARCHAR(50) NOT NULL,
    code_system VARCHAR(100) NOT NULL,
    description TEXT NOT NULL
);

INSERT INTO t2d_cohort (
    patient_id,
    diagnosis_time,
    diagnosis_code,
    code_system,
    description
)
SELECT
    patient_id,
    start_time,
    code,
    code_system,
    description
FROM conditions
WHERE code = '44054006';