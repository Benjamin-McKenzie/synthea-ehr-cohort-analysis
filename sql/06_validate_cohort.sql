
-- 06_validate_cohort.sql
-- Validate the type 2 diabetes (T2D) cohort.
--
-- Cohort definition:
--   SNOMED-CT code 44054006
--   Explicitly recorded type 2 diabetes diagnosis
--
-- Expected cohort size: 95 unique patients


-- 1. Validate total cohort size
-- Expected: 95 records

SELECT
    COUNT(*) AS cohort_size
FROM t2d_cohort;


-- 2. Validate patient uniqueness
-- Expected: 95 total records and 95 unique patients
-- Confirms that each patient appears exactly once.

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT patient_id) AS unique_patients
FROM t2d_cohort;


-- 3. Validate diagnosis terminology and description
-- Expected: one diagnosis-code combination,
-- SNOMED-CT code 44054006, representing 95 patients.

SELECT
    diagnosis_code,
    code_system,
    description,
    COUNT(*) AS patient_count
FROM t2d_cohort
GROUP BY
    diagnosis_code,
    code_system,
    description;
