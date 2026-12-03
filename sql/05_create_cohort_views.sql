-- 05_create_cohort_views.sql
-- Create views for retrieving longitudinal records
-- belonging to the type 2 diabetes cohort.

-- 1. Patient demographics and cohort diagnosis metadata
CREATE OR REPLACE VIEW t2d_patients AS
SELECT
    p.*,
    c.diagnosis_time,
    c.diagnosis_code,
    c.code_system,
    c.description AS diagnosis_description
FROM patients p
JOIN t2d_cohort c
    ON p.id = c.patient_id;


-- 2. Healthcare encounters
CREATE OR REPLACE VIEW t2d_encounters AS
SELECT e.*
FROM encounters e
JOIN t2d_cohort c
    ON e.patient_id = c.patient_id;


-- 3. All recorded patient conditions
CREATE OR REPLACE VIEW t2d_conditions AS
SELECT cond.*
FROM conditions cond
JOIN t2d_cohort c
    ON cond.patient_id = c.patient_id;


-- 4. Clinical observations and measurements
CREATE OR REPLACE VIEW t2d_observations AS
SELECT o.*
FROM observations o
JOIN t2d_cohort c
    ON o.patient_id = c.patient_id;


-- 5. Medication records
CREATE OR REPLACE VIEW t2d_medications AS
SELECT m.*
FROM medications m
JOIN t2d_cohort c
    ON m.patient_id = c.patient_id;
