-- 1. Patient demographics
CREATE TABLE patients (
    id UUID PRIMARY KEY,                  -- Native UUID type for Synthea identifiers
    birthdate DATE NOT NULL,              -- DATE: no time component needed
    deathdate DATE,                       -- Nullable: 1,000 missing values
    gender VARCHAR(20),                   -- Short categorical strings - 20 char max fine
    race VARCHAR(100),                    -- Categorical text, allows longer labels
    ethnicity VARCHAR(100),               -- Categorical text, allows longer labels
    state VARCHAR(100)                    -- State name, allows longer labels
);


-- 2. Healthcare encounters
CREATE TABLE encounters (
    id UUID PRIMARY KEY,                  -- Native UUID type for Synthea identifiers
    start_time TIMESTAMPTZ NOT NULL,      -- Timezones accounted, source timestamps are UTC
    stop_time TIMESTAMPTZ NOT NULL,       
    patient_id UUID NOT NULL REFERENCES patients(id), -- Enforces valid patient linkage
    encounter_class VARCHAR(50),          -- Short categorical labels, 50 chars enough
    description TEXT,                     -- Variable length descriptions, no fixed limit
    reason_code VARCHAR(50),              -- Identifier stored as text, not number
    reason_description TEXT,              -- Variable length description

    CHECK (stop_time >= start_time)       -- Prevents encounters ending before they start
);


-- 3. Patient conditions and diagnoses
CREATE TABLE conditions (
    condition_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    -- Database-generated unique ID; BIGINT allows a large record count

    start_time TIMESTAMP NOT NULL,        -- Source has no timezone information
    end_time TIMESTAMP,                   -- Nullable: 10,915 missing values
    patient_id UUID NOT NULL REFERENCES patients(id), -- Enforces valid patient linkage
    encounter_id UUID NOT NULL REFERENCES encounters(id), -- Enforces valid encounter linkage
    code VARCHAR(50) NOT NULL,            -- Terminology code stored as text, 50 chars
    code_system VARCHAR(100) NOT NULL,    -- Terminology system - SNOMED-CT
    description TEXT NOT NULL,            -- Variable-length condition descriptions

    CHECK (end_time IS NULL OR end_time >= start_time)
    -- Allows missing end dates but prevents invalid date ranges
);


-- 4. Clinical observations and measurements
CREATE TABLE observations (
    observation_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    -- Database-generated unique ID; source has no record identifier

    observation_time TIMESTAMPTZ NOT NULL, -- Source timestamps include UTC
    patient_id UUID NOT NULL REFERENCES patients(id), -- Enforces valid patient linkage
    encounter_id UUID REFERENCES encounters(id), -- Nullable: 31,860 missing values
    category VARCHAR(50),                 -- Short category labels; 50 chars is ample
    code VARCHAR(50) NOT NULL,             -- Terminology identifier stored as text
    description TEXT NOT NULL,             -- Variable-length observation descriptions
    value TEXT NOT NULL,                   -- Supports both numeric and text results
    units VARCHAR(100),                    -- Short unit labels; 100 allows longer formats
    value_type VARCHAR(30) NOT NULL        -- "numeric" or "text"; 30 allows future labels
);


-- 5. Medication records
CREATE TABLE medications (
    medication_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    -- Database-generated unique ID; source has no record identifier

    start_time TIMESTAMPTZ NOT NULL,       -- Source timestamps include UTC
    end_time TIMESTAMPTZ,                  -- Nullable: 3,001 missing values

    patient_id UUID NOT NULL REFERENCES patients(id), -- Enforces valid patient linkage
    payer_id UUID,                         -- Retained source ID; payer table excluded
    encounter_id UUID NOT NULL REFERENCES encounters(id), -- Enforces valid encounter linkage

    code VARCHAR(50) NOT NULL,             -- Medication code stored as text
    description TEXT NOT NULL,             -- Variable-length medication descriptions

    base_cost NUMERIC(12, 2),              -- Exact decimal; 12 digits total, 2 decimal places
    payer_coverage NUMERIC(12, 2),         -- Exact decimal for monetary amounts
    dispenses INTEGER,                     -- Whole-number count; no decimal component
    total_cost NUMERIC(12, 2),             -- Exact decimal for monetary amounts

    reason_code VARCHAR(50),               -- Optional terminology code
    reason_description TEXT                -- Optional variable-length description
);
