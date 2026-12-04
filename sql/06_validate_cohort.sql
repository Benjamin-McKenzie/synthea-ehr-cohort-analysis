
-- 06_validate_cohort.sql
-- Validate the type 2 diabetes (T2D) cohort and its longitudinal views.
--
-- Cohort definition:
--   SNOMED-CT code 44054006
--   Explicitly recorded type 2 diabetes diagnosis
--
-- Source: conditions table
-- Expected cohort size: 95 unique patients


-- 1. Validate total cohort size
--------------------------------------------------------------
-- Expected: 95 records.

SELECT
    COUNT(*) AS cohort_size
FROM t2d_cohort;


-- 2. Validate patient uniqueness
--------------------------------------------------------------
-- Expected: 95 total records and 95 unique patients
-- Confirms each patient appears exactly once

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT patient_id) AS unique_patients
FROM t2d_cohort;


-- 3. Validate diagnosis terminology and description
--------------------------------------------------------------
-- Expected: one diagnosis-code combination:
--   Code: 44054006
--   System: SNOMED-CT
--   Description: Diabetes mellitus type 2 (disorder)
--   Patient count: 95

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



-- 4. Validate longitudinal cohort views
--------------------------------------------------------------
-- Views created by: 05_create_cohort_views.sql
--
-- Expected record counts from the current dataset:
--   Patients:      95
--   Encounters:    13,573
--   Conditions:    8,455
--   Observations:  267,543
--   Medications:   20,569

SELECT
    'patients' AS table_name,
    COUNT(*) AS record_count
FROM t2d_patients

UNION ALL

SELECT 'encounters', COUNT(*)
FROM t2d_encounters

UNION ALL

SELECT 'conditions', COUNT(*)
FROM t2d_conditions

UNION ALL

SELECT 'observations', COUNT(*)
FROM t2d_observations

UNION ALL

SELECT 'medications', COUNT(*)
FROM t2d_medications;


-- 5. Validate patient coverage across longitudinal views
--------------------------------------------------------------
-- Counts the number of distinct cohort patients represented
-- in each view. The current dataset has all 95 patients
-- represented in every view.

SELECT
    'patients' AS table_name,
    COUNT(DISTINCT id) AS unique_patients
FROM t2d_patients

UNION ALL

SELECT 'encounters', COUNT(DISTINCT patient_id)
FROM t2d_encounters

UNION ALL

SELECT 'conditions', COUNT(DISTINCT patient_id)
FROM t2d_conditions

UNION ALL

SELECT 'observations', COUNT(DISTINCT patient_id)
FROM t2d_observations

UNION ALL

SELECT 'medications', COUNT(DISTINCT patient_id)
FROM t2d_medications;
