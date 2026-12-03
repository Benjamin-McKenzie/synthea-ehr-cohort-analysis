-- 03_create_indexes.sql
-- Indexes for patient-level and longitudinal queries.
-- Run after the source data has been loaded.

-- Retrieve a patient's encounters chronologically.
CREATE INDEX idx_encounters_patient_start
    ON encounters (patient_id, start_time);

-- Filter a patient's conditions by diagnosis code and date.
CREATE INDEX idx_conditions_patient_code_time
    ON conditions (patient_id, code, start_time);

-- Retrieve specific observations for a patient over time.
CREATE INDEX idx_observations_patient_code_time
    ON observations (patient_id, code, observation_time);

-- Retrieve a patient's medication history chronologically.
CREATE INDEX idx_medications_patient_start
    ON medications (patient_id, start_time);

-- Support joins from longitudinal records to encounters.
CREATE INDEX idx_conditions_encounter
    ON conditions (encounter_id);

CREATE INDEX idx_observations_encounter
    ON observations (encounter_id);

CREATE INDEX idx_medications_encounter
    ON medications (encounter_id);

-- Refresh planner statistics after creating indexes.
ANALYZE patients;
ANALYZE encounters;
ANALYZE conditions;
ANALYZE observations;
ANALYZE medications;
