
-- 02_load_data.sql
-- Load selected fields from Synthea CSV files into PostgreSQL.
-- Full source CSVs are first imported into temporary staging tables.
-- Run from the project root using psql.

BEGIN;


-- ============================================================
-- 1. PATIENTS
-- Source: 28 columns
-- Destination: 7 columns
-- ============================================================

CREATE TEMP TABLE patients_staging (
    id TEXT,
    birthdate TEXT,
    deathdate TEXT,
    ssn TEXT,
    drivers TEXT,
    passport TEXT,
    prefix TEXT,
    first_name TEXT,
    middle TEXT,
    last_name TEXT,
    suffix TEXT,
    maiden TEXT,
    marital TEXT,
    race TEXT,
    ethnicity TEXT,
    gender TEXT,
    birthplace TEXT,
    address TEXT,
    city TEXT,
    state TEXT,
    county TEXT,
    fips TEXT,
    zip TEXT,
    lat TEXT,
    lon TEXT,
    healthcare_expenses TEXT,
    healthcare_coverage TEXT,
    income TEXT
) ON COMMIT DROP;

\copy patients_staging FROM 'data/raw/synthea-output/csv/patients.csv' WITH (FORMAT CSV, HEADER TRUE);

INSERT INTO patients (
    id, birthdate, deathdate, gender, race, ethnicity, state
)
SELECT
    id::UUID,
    birthdate::DATE,
    deathdate::DATE,
    gender,
    race,
    ethnicity,
    state
FROM patients_staging;


-- ============================================================
-- 2. ENCOUNTERS
-- Source: 15 columns
-- Destination: 8 columns
-- ============================================================

CREATE TEMP TABLE encounters_staging (
    id TEXT,
    start_time TEXT,
    stop_time TEXT,
    patient_id TEXT,
    organization TEXT,
    provider TEXT,
    payer TEXT,
    encounter_class TEXT,
    code TEXT,
    description TEXT,
    base_encounter_cost TEXT,
    total_claim_cost TEXT,
    payer_coverage TEXT,
    reason_code TEXT,
    reason_description TEXT
) ON COMMIT DROP;

\copy encounters_staging FROM 'data/raw/synthea-output/csv/encounters.csv' WITH (FORMAT CSV, HEADER TRUE);

INSERT INTO encounters (
    id, start_time, stop_time, patient_id,
    encounter_class, description, reason_code, reason_description
)
SELECT
    id::UUID,
    start_time::TIMESTAMPTZ,
    stop_time::TIMESTAMPTZ,
    patient_id::UUID,
    encounter_class,
    description,
    reason_code,
    reason_description
FROM encounters_staging;


-- ============================================================
-- 3. CONDITIONS
-- Source: 7 columns
-- Destination: 6 columns
-- condition_id is generated automatically.
-- ============================================================

CREATE TEMP TABLE conditions_staging (
    start_time TEXT,
    stop_time TEXT,
    patient_id TEXT,
    encounter_id TEXT,
    system TEXT,
    code TEXT,
    description TEXT
) ON COMMIT DROP;

\copy conditions_staging FROM 'data/raw/synthea-output/csv/conditions.csv' WITH (FORMAT CSV, HEADER TRUE);

INSERT INTO conditions (
    start_time, end_time, patient_id, encounter_id, code, description
)
SELECT
    start_time::TIMESTAMP,
    stop_time::TIMESTAMP,
    patient_id::UUID,
    encounter_id::UUID,
    code,
    description
FROM conditions_staging;


-- ============================================================
-- 4. OBSERVATIONS
-- Source: 9 columns
-- Destination: 9 columns
-- observation_id is generated automatically.
-- ============================================================

CREATE TEMP TABLE observations_staging (
    observation_time TEXT,
    patient_id TEXT,
    encounter_id TEXT,
    category TEXT,
    code TEXT,
    description TEXT,
    value TEXT,
    units TEXT,
    value_type TEXT
) ON COMMIT DROP;

\copy observations_staging FROM 'data/raw/synthea-output/csv/observations.csv' WITH (FORMAT CSV, HEADER TRUE);

INSERT INTO observations (
    observation_time, patient_id, encounter_id, category,
    code, description, value, units, value_type
)
SELECT
    observation_time::TIMESTAMPTZ,
    patient_id::UUID,
    encounter_id::UUID,
    category,
    code,
    description,
    value,
    units,
    value_type
FROM observations_staging;


-- ============================================================
-- 5. MEDICATIONS
-- Source: 13 columns
-- Destination: 13 columns
-- medication_id is generated automatically.
-- ============================================================

CREATE TEMP TABLE medications_staging (
    start_time TEXT,
    stop_time TEXT,
    patient_id TEXT,
    payer_id TEXT,
    encounter_id TEXT,
    code TEXT,
    description TEXT,
    base_cost TEXT,
    payer_coverage TEXT,
    dispenses TEXT,
    total_cost TEXT,
    reason_code TEXT,
    reason_description TEXT
) ON COMMIT DROP;

\copy medications_staging FROM 'data/raw/synthea-output/csv/medications.csv' WITH (FORMAT CSV, HEADER TRUE);

INSERT INTO medications (
    start_time, end_time, patient_id, payer_id, encounter_id,
    code, description, base_cost, payer_coverage, dispenses,
    total_cost, reason_code, reason_description
)
SELECT
    start_time::TIMESTAMPTZ,
    stop_time::TIMESTAMPTZ,
    patient_id::UUID,
    payer_id::UUID,
    encounter_id::UUID,
    code,
    description,
    base_cost::NUMERIC(12, 2),
    payer_coverage::NUMERIC(12, 2),
    dispenses::INTEGER,
    total_cost::NUMERIC(12, 2),
    reason_code,
    reason_description
FROM medications_staging;


COMMIT;
