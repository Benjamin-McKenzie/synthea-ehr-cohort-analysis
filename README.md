# Clinical Data Engineering and Cohort Analysis Using Synthetic EHR Data

## Project Overview

This project demonstrates an end-to-end clinical data engineering and exploratory cohort analysis workflow using synthetic electronic health record (EHR) data generated with [Synthea](https://github.com/synthetichealth/synthea).

The project uses PostgreSQL to organize heterogeneous clinical records into a relational database, defines a type 2 diabetes (T2D) cohort using a standardized diagnosis code, and retrieves longitudinal patient records for analysis with Python and pandas.

The analysis examines cohort composition, longitudinal record availability, patient-level documentation patterns, data quality, missingness, and selected clinical measurements.

**Key components:**
- Relational database design and PostgreSQL data loading.
- SQL-based cohort extraction and validation.
- Longitudinal record retrieval across multiple clinical domains.
- Patient-level feature construction using Python and pandas.
- Exploratory analysis of record distributions, missingness, and observation composition.

## Dataset

The project uses synthetic EHR records generated with [Synthea](https://github.com/synthetichealth/synthea).

The generated dataset contains 1,146 patients. Five CSV files were selected for the relational database:

| Source file | Description |
|---|---|
| `patients.csv` | Patient demographics |
| `encounters.csv` | Healthcare encounters |
| `conditions.csv` | Diagnoses and other recorded conditions |
| `observations.csv` | Laboratory measurements, vital signs, surveys, and other observations |
| `medications.csv` | Medication records |

The database contains approximately 1.05 million records across these five tables.

### Data generation

The dataset was generated using seed `20261202`, with a requested population of 1,000 patients. Synthea generated 1,146 patients in the resulting dataset.

To reproduce the generation process, clone and configure the [Synthea generator](https://github.com/synthetichealth/synthea), then run the following command from its repository directory.

Replace the project directory path if your local directory structure differs.

```bash
cd ~/projects/synthea-generator

PROJECT_DIR="$HOME/projects/synthea-ehr-cohort-analysis"

./run_synthea \
    -s 20261202 \
    -p 1000 \
    --exporter.csv.export=true \
    --exporter.fhir.export=false \
    --exporter.baseDirectory="$PROJECT_DIR/data/raw/synthea-output/"
```

The required CSV files should be located in:

```text
data/
└── raw/
    └── synthea-output/
        └── csv/
            ├── patients.csv
            ├── encounters.csv
            ├── conditions.csv
            ├── observations.csv
            └── medications.csv
```

Raw and processed data directories are excluded from version control. The generated data must be obtained separately before running the database pipeline.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data analysis and feature construction |
| pandas | Data manipulation and aggregation |
| NumPy | Numerical operations |
| Matplotlib / Seaborn | Exploratory visualizations |
| PostgreSQL | Relational database |
| SQL | Schema design, data loading, cohort extraction, and validation |
| SQLAlchemy | Python-to-PostgreSQL connectivity |
| Psycopg 3 | PostgreSQL database driver |
| JupyterLab | Interactive analysis |

## Repository Structure

```text
synthea-ehr-cohort-analysis/
│
├── data/
│   ├── raw/
│   │   └── synthea-output/
│   │       └── csv/
│   └── processed/
│
├── notebooks/
│   ├── 01_data_exploration.ipynb
│   └── 02_cohort_analysis.ipynb
│
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_load_data.sql
│   ├── 03_create_indexes.sql
│   ├── 04_extract_t2d_cohort.sql
│   ├── 05_create_cohort_views.sql
│   └── 06_validate_cohort.sql
│
├── requirements.txt
└── README.md
```

## Database Design and Pipeline

The PostgreSQL database contains five core relational tables:

- `patients`
- `encounters`
- `conditions`
- `observations`
- `medications`

Patient and encounter identifiers are used to maintain relationships between clinical records. Primary keys, foreign keys, appropriate data types, and indexes support data integrity and longitudinal queries.

The database pipeline is organized into six sequential SQL scripts:

| Order | Script | Function |
|---|---|---|
| 1 | `01_create_tables.sql` | Create relational tables and constraints |
| 2 | `02_load_data.sql` | Load CSV data through staging tables and populate permanent tables |
| 3 | `03_create_indexes.sql` | Create indexes and analyze tables |
| 4 | `04_extract_t2d_cohort.sql` | Extract the type 2 diabetes cohort |
| 5 | `05_create_cohort_views.sql` | Create longitudinal cohort views |
| 6 | `06_validate_cohort.sql` | Validate cohort composition and record coverage |

The resulting cohort table is `t2d_cohort`. Five views provide access to cohort patients and their longitudinal records:

- `t2d_patients`
- `t2d_encounters`
- `t2d_conditions`
- `t2d_observations`
- `t2d_medications`

The views retrieve records using patient identifiers, preserving records with missing encounter identifiers where applicable.

## Cohort Definition

The analysis focuses on patients with an explicitly recorded type 2 diabetes diagnosis.

Cohort selection uses the SNOMED-CT code:

`44054006` — Diabetes mellitus type 2 (disorder)

The resulting cohort contains:

| Measure | Result |
|---|---:|
| Total generated patients | 1,146 |
| Patients meeting the cohort definition | 95 |
| Cohort proportion | 8.29% |
| Unique cohort patients | 95 |
| Patients with matching longitudinal records across all five views | 95 |

Each selected patient has exactly one matching diagnosis record.

The cohort definition is based on an explicitly recorded diagnosis, not an inference from medication use, laboratory measurements, or related complications.

## Analysis and Findings

The analysis is documented in two Jupyter notebooks.

### 1. Initial data exploration

`01_data_exploration.ipynb`

Examines the source data, including:
- Table structure and data types.
- Record counts and identifier uniqueness.
- Missingness and referential integrity.
- Date consistency.
- Distributions and characteristics of the source records.

### 2. Cohort analysis

`02_cohort_analysis.ipynb`

Examines the extracted T2D cohort and its longitudinal records, including:
- Cohort extraction and validation.
- DataFrame schemas and missingness.
- Age at recorded diagnosis.
- Patient-level longitudinal record counts.
- Record-count distributions and concentration.
- Observation category composition and patient coverage.
- Numeric versus text-valued observations.
- HbA1c and blood glucose measurement distributions.

### Selected findings

**Patient-level characteristics**

- Median age at recorded diagnosis: 46 years.
- Age range: 19–76 years.
- Median encounter count: 75 per patient.
- Median condition count: 47 per patient.
- Median observation count: 808 per patient.
- Median medication count: 58 per patient.

Record volumes varied substantially across patients. The ten patients with the highest record counts accounted for approximately 35–46% of records, depending on the record type.

**Observation composition**

The 95 cohort patients had 267,543 observation records.

| Observation category | Records | Percentage |
|---|---:|---:|
| Laboratory | 149,605 | 55.92% |
| Survey | 74,116 | 27.70% |
| Vital signs | 33,400 | 12.48% |
| Exam | 3,577 | 1.34% |
| Social history | 3,098 | 1.16% |

Laboratory, survey, and vital-sign observations together accounted for approximately 96.10% of observation records.

**Selected measurements**

| Measurement | Records | Mean | Median |
|---|---:|---:|---:|
| HbA1c (%) | 4,135 | 4.18 | 4.00 |
| Blood glucose (mg/dL) | 3,910 | 105.24 | 104.60 |

All selected measurements were successfully converted to numeric values. Their distributions contained distinct concentrations and gaps, illustrating the importance of examining generated measurements rather than assuming they follow realistic clinical distributions.

## Data Quality and Validation

Data quality checks were performed throughout the database and analysis workflows.

These included:
- Primary identifier uniqueness.
- Patient and encounter foreign-key consistency.
- Date consistency checks.
- Cohort uniqueness and diagnosis-code validation.
- Patient coverage across longitudinal views.
- Missingness analysis across clinical domains.
- Numeric conversion validation for selected measurements.

All 95 cohort patients had corresponding records in each longitudinal view.

Some missingness was structurally expected. For example, observation records with missing encounter identifiers were retained when their patient identifiers were valid.

Twenty-three medication records had end dates earlier than their start dates. These anomalies were preserved and documented rather than silently modified or excluded.

## Reproducing the Project

### Requirements

- Python
- PostgreSQL
- Synthea-generated CSV files
- Git

### 1. Clone the repository

```bash
git clone <repository-url>
cd synthea-ehr-cohort-analysis
```

### 2. Create and activate a Python environment

```bash
python3 -m venv .venv
source .venv/bin/activate
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Generate or obtain the Synthea CSV files

Follow the data generation instructions above and place the five required CSV files under:

`data/raw/synthea-output/csv/`

### 5. Create the PostgreSQL database

Create a local database named `synthea_ehr`:

```bash
createdb synthea_ehr
```

Alternatively, use your PostgreSQL administration tools to create the database.

### 6. Execute the SQL pipeline

Run all six SQL scripts sequentially from the project root:

```bash
psql -d synthea_ehr -f sql/01_create_tables.sql
psql -d synthea_ehr -f sql/02_load_data.sql
psql -d synthea_ehr -f sql/03_create_indexes.sql
psql -d synthea_ehr -f sql/04_extract_t2d_cohort.sql
psql -d synthea_ehr -f sql/05_create_cohort_views.sql
psql -d synthea_ehr -f sql/06_validate_cohort.sql
```

The scripts are intended to be executed in order against a newly created database. For a complete rerun, recreate the database before executing the pipeline.

### 7. Configure the database connection

The cohort analysis notebook uses SQLAlchemy and Psycopg 3.

By default, it connects to a local PostgreSQL database named `synthea_ehr`:

```python
database_url = os.getenv(
    "DATABASE_URL",
    "postgresql+psycopg:///synthea_ehr"
)

engine = create_engine(database_url)
```

For a different PostgreSQL configuration, define the `DATABASE_URL` environment variable before launching JupyterLab:

```bash
export DATABASE_URL="postgresql+psycopg://username:password@localhost:5432/synthea_ehr"
```

Do not commit database credentials to version control.

### 8. Run the notebooks

Launch JupyterLab from the project root:

```bash
jupyter lab
```

Execute the notebooks in order:

1. `01_data_exploration.ipynb`
2. `02_cohort_analysis.ipynb`

## Limitations

This project uses synthetic EHR data generated by Synthea. The records do not represent actual patients or real-world clinical practice.

Additional limitations include:

- The cohort includes only patients with an explicitly recorded type 2 diabetes diagnosis.
- The cohort proportion is not an estimate of real-world disease prevalence.
- Observation and record-count summaries describe generated records, not independent patients.
- Patients with more generated records contribute more observations to record-level distributions.
- Synthetic measurement distributions may reflect generation rules rather than realistic clinical patterns.
- The analysis is descriptive and does not establish causal relationships, evaluate treatment effectiveness, or assess clinical outcomes.

The project demonstrates a reproducible clinical data engineering and exploratory analysis workflow, not a clinical study or validated predictive model.

## Project Scope

The focus is on relational data engineering, cohort definition, longitudinal record retrieval, data validation, and exploratory analysis.

Machine learning, predictive modeling, clinical outcome evaluation, and real-world population inference are outside the scope of this project.