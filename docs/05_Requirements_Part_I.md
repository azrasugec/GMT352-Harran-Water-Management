# System Requirements – Part I

## 1. System Purpose

The proposed system will organise agricultural parcels, Landsat 8/9 observations, SEBAL-derived evapotranspiration estimates, meteorological observations and water-management information within an integrated spatial database.

The system will support spatial, temporal and attribute-based queries for agricultural water-management applications in the Harran Plain.

## 2. System Boundary

The system will include:

- Agricultural parcel geometries.
- Water-management units.
- Landsat 8/9 satellite acquisitions.
- SEBAL-derived ETa observations.
- NDVI and land-surface-temperature information.
- Meteorological observations.
- Irrigation or water-supply records.
- Data-source and data-quality information.
- Spatial and temporal database queries.

The system will not include:

- Automatic control of irrigation infrastructure.
- Real-time operation of pumps or irrigation gates.
- Financial transactions.
- Real personal information about farmers.
- Official calculation of national SDG indicators.
- Automatic allocation of water to farmers.
- Confidential data from previous projects.

## 3. Main Actors

### 3.1 Water-Management Specialist

The water-management specialist will analyse water-consumption patterns, compare management units and identify areas requiring further investigation.

### 3.2 Agricultural Engineer

The agricultural engineer will evaluate parcel conditions using ETa, NDVI, land-surface temperature and meteorological information.

### 3.3 GIS and Remote-Sensing Specialist

The GIS and remote-sensing specialist will manage spatial data, satellite observations, derived products and data-quality information.

### 3.4 Database Administrator

The database administrator will manage database tables, relationships, user access, data integrity and backups.

### 3.5 Researcher

The researcher will query historical observations and analyse spatial and temporal changes.

### 3.6 Farmer

A farmer may receive parcel-level information or recommendations. The farmer will not directly access information belonging to other farmers.

## 4. Functional Requirements

Functional requirements describe what the system must do.

### FR-01 – Parcel Management

The system shall store agricultural parcel geometries and non-identifying parcel codes.

### FR-02 – Water-Management Units

The system shall associate each agricultural parcel with an appropriate water-management unit.

### FR-03 – Satellite Acquisition Management

The system shall store information about Landsat 8/9 acquisitions, including satellite, sensor, acquisition date, product identifier and processing level.

### FR-04 – Evapotranspiration Observations

The system shall store SEBAL-derived actual evapotranspiration observations associated with parcels and satellite acquisitions.

### FR-05 – Environmental Indicators

The system shall store relevant environmental indicators such as NDVI and land-surface temperature.

### FR-06 – Meteorological Observations

The system shall store meteorological observations required for evapotranspiration analysis.

### FR-07 – Irrigation Records

The system shall store artificial or permitted irrigation and water-supply records associated with parcels or management units.

### FR-08 – Data Provenance

The system shall record whether data are observed, derived or synthetic.

### FR-09 – Data-Quality Information

The system shall store data-quality information, including cloud conditions or quality flags where applicable.

### FR-10 – Temporal Queries

The system shall allow observations to be queried by date or date range.

### FR-11 – Spatial Queries

The system shall support spatial queries based on parcel geometry, management units and irrigation infrastructure.

### FR-12 – Parcel Comparison

The system shall allow ETa, NDVI and land-surface-temperature values to be compared between parcels.

### FR-13 – Management-Unit Comparison

The system shall calculate and compare summary statistics for water-management units.

### FR-14 – High-ETa Identification

The system shall identify parcels with ETa values above a user-defined threshold.

### FR-15 – Historical Analysis

The system shall support comparisons between different observation dates and years.

## 5. Data Requirements

### DR-01

Every entity shall have a unique primary key.

### DR-02

Foreign keys shall be used to maintain relationships between database tables.

### DR-03

Spatial geometries shall be stored using an appropriate and documented coordinate reference system.

### DR-04

Observation records shall contain an observation date.

### DR-05

Measurement values shall include their units.

### DR-06

Real and artificial records shall be distinguishable through a data-source field.

### DR-07

Missing observations shall be stored as null values rather than misleading numerical values.

### DR-08

Restricted or personally identifiable information shall not be included in the public repository.

### DR-09

The database implementation shall contain at least 200 artificial records per table in accordance with the course requirement.

### DR-10

At least one real-life dataset shall be integrated into the database.

## 6. Non-Functional Requirements

### NFR-01 – Usability

Table names, field names and query outputs shall be understandable and documented.

### NFR-02 – Data Integrity

Primary keys, foreign keys, constraints and valid-value checks shall be used to reduce inconsistent records.

### NFR-03 – Reproducibility

Database-creation scripts, artificial-data-generation scripts and queries shall be documented in the GitHub repository.

### NFR-04 – Privacy

The public version of the database shall not contain personally identifiable or confidential information.

### NFR-05 – Transparency

Synthetic, observed and derived records shall be clearly identified.

### NFR-06 – Maintainability

The database design shall allow additional observation dates, parcels and management units to be added without redesigning the complete system.

### NFR-07 – Interoperability

The system shall use commonly supported spatial-data formats and shall be compatible with PostgreSQL, PostGIS, Python and QGIS.

### NFR-08 – Performance

The sample database shall return the required demonstration queries within a reasonable time.

## 7. Initial System Outputs

The system is expected to produce:

- Tables of parcel-based ETa observations.
- Comparisons between observation dates.
- Summary statistics for water-management units.
- Lists of parcels exceeding selected ETa thresholds.
- Spatial-query results.
- Maps showing parcel-level indicators.
- Query outputs demonstrating the operation of the database.

## 8. Requirement Priorities

### Must Have

- Spatial parcel database.
- At least five related entities.
- Landsat acquisition records.
- ETa observations.
- Meteorological information.
- Real and artificial data distinction.
- At least 200 artificial records per table.
- At least five database queries.
- One real-life dataset.
- ER diagram and three additional design diagrams.

### Should Have

- NDVI and land-surface-temperature observations.
- Management-unit summaries.
- Data-quality flags.
- Maps of query results.

### Could Have

- Simple user interface.
- Automated data import.
- Additional crop information.
- Interactive visualisation.

### Out of Scope

- Operational irrigation control.
- Real-time water allocation.
- Official farmer evaluation.
- Full web or mobile application.
