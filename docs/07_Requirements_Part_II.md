# System Requirements – Part II

## 1. Purpose

This document refines the initial requirements and defines the business rules, use cases and acceptance criteria for the proposed system.

These requirements will guide the ER diagram, class diagram, use-case diagram, sequence diagram and database implementation.

## 2. Implementation Scope

The course implementation will consist of a PostgreSQL/PostGIS database, data-import and artificial-data-generation scripts, SQL queries and QGIS visualisations.

User roles describe intended system responsibilities. A complete web application and farmer login interface are outside the course implementation scope.

## 3. Main Data Entities

The database will contain the following main entities:

- Water_Management_Unit
- Agricultural_Parcel
- Crop
- Satellite_Acquisition
- Environmental_Observation
- Meteorological_Station
- Meteorological_Observation
- Irrigation_Event

A supporting Parcel_Crop entity will connect parcels and crops and store cultivation periods.

## 4. Business Rules

### BR-01 – Unique Identifiers

Every table shall have a primary key that uniquely identifies each record.

### BR-02 – Parcel Membership

Each agricultural parcel shall belong to exactly one water-management unit in the demonstration dataset.

A water-management unit may contain zero or many parcels.

### BR-03 – Parcel Geometry

Parcel geometries shall be valid polygons or multipolygons.

Parcel areas shall be calculated in square metres using EPSG:32637. Areas may also be reported in hectares.

### BR-04 – Crop History

A crop type may occur in many parcels.

A parcel may have different crops during different cultivation periods. The Parcel_Crop table shall store the parcel, crop, start date and end date.

The end date shall not precede the start date.

### BR-05 – Satellite Acquisitions

Each satellite-acquisition record shall identify one Landsat scene using a unique product identifier.

The satellite field shall distinguish Landsat 8 from Landsat 9.

### BR-06 – Environmental Observations

Each environmental-observation record shall refer to one parcel and one satellite acquisition.

A parcel and acquisition pair shall have at most one environmental-observation record in the initial implementation.

ETa, NDVI and land-surface temperature shall represent parcel-level statistics derived from the same acquisition.

### BR-07 – Units

Daily actual evapotranspiration shall be stored in mm/day.

Land-surface temperature and air temperature shall be stored in degrees Celsius.

NDVI shall be dimensionless and within the interval from -1 to 1.

Irrigation volume shall be stored in cubic metres.

### BR-08 – Meteorological Observations

Each meteorological observation shall refer to one station and one date.

Each station and date pair shall be unique for daily observations.

Gridded meteorological data, if used, shall be identified as gridded data rather than presented as measurements from a real station.

### BR-09 – Irrigation Events

Each irrigation event shall refer to one parcel and include an event date and positive water volume.

Several irrigation events may occur for the same parcel.

### BR-10 – Data Provenance

Records shall distinguish observed, derived and synthetic data.

A derived record based on synthetic inputs shall also be identifiable as synthetic.

Source identifiers and processing information shall be recorded where relevant.

### BR-11 – Quality and Missing Data

Missing measurements shall be stored as NULL.

Cloud-affected or otherwise unreliable observations shall be flagged and excluded from default analytical summaries.

The number of valid pixels used for parcel statistics shall be recorded where available.

### BR-12 – Scientific Interpretation

ETa shall not be interpreted as irrigation-water application.

High ETa alone shall not be used to classify a parcel as inefficient or water-stressed.

Daily ETa observations from irregular satellite dates shall not be summed directly to claim seasonal consumption without a documented temporal-integration method.

### BR-13 – Demonstration Data

Every implemented table shall contain at least 200 artificial records for the course demonstration.

Synthetic stations, management units and satellite records shall not be presented as real features or actual acquisitions.

At least one real-life dataset shall also be integrated.

## 5. Main Use Cases

| ID | Use Case | Main Actor | Expected Output |
|---|---|---|---|
| UC-01 | Import parcel geometries | GIS specialist | Valid spatial parcel records |
| UC-02 | Register satellite acquisitions and derived observations | Remote-sensing specialist | Linked acquisition and environmental records |
| UC-03 | Query parcel history by date range | Agricultural engineer or researcher | Date-ordered parcel observations |
| UC-04 | Compare management units | Water-management specialist | Unit-level ETa summary statistics |
| UC-05 | Identify parcels above an ETa threshold | Agricultural engineer | Filtered parcel list and map |
| UC-06 | Review irrigation events | Water-management specialist | Parcel irrigation records and totals |
| UC-07 | Examine meteorological conditions | Researcher | Daily meteorological observations |
| UC-08 | Maintain database integrity | Database administrator | Valid keys, relationships and constraints |

## 6. Demonstration Queries

The implementation shall include at least the following five queries:

### Q-01 – Parcel Observation History

Retrieve ETa, NDVI and land-surface-temperature observations for a selected parcel and date range.

### Q-02 – Management-Unit Comparison

Calculate area-weighted mean ETa for each management unit on a selected acquisition date.

Only parcels with valid observations shall be included. The area represented by valid observations shall also be reported.

### Q-03 – ETa Threshold Query

Identify parcels exceeding a user-selected ETa threshold on a selected date.

Return parcel identifiers, ETa values and geometries.

### Q-04 – Spatial Proximity Query

Find parcels within a specified distance of a selected meteorological station.

Distances shall be calculated in metres using the projected coordinate reference system.

### Q-05 – Irrigation Summary

Calculate total irrigation volume per parcel during a selected period.

Observed and synthetic records shall be reported separately.

## 7. Acceptance Criteria

| ID | Requirement | Acceptance Test |
|---|---|---|
| AC-01 | Relational database | All tables have primary keys and required foreign keys |
| AC-02 | Valid spatial data | Parcel geometries pass geometry-validity checks |
| AC-03 | Referential integrity | Inserting an invalid foreign key is rejected |
| AC-04 | Crop history | A parcel can be linked to different crops in separate periods |
| AC-05 | Observation uniqueness | Duplicate parcel-acquisition pairs are rejected |
| AC-06 | Measurement validity | Invalid NDVI values and non-positive irrigation volumes are rejected |
| AC-07 | Data provenance | Real, derived and synthetic records can be filtered |
| AC-08 | Demonstration size | Every table contains at least 200 synthetic records |
| AC-09 | Real-data integration | At least one documented real dataset is loaded and queried |
| AC-10 | Working queries | All five demonstration queries execute and return interpretable results |
| AC-11 | Spatial visualisation | At least one spatial-query result can be displayed in QGIS |
| AC-12 | Documentation | Scripts, diagrams and data-source descriptions are available in the repository |

## 8. Design Diagrams

The following diagrams will document the system:

1. Entity–Relationship Diagram
2. Class Diagram
3. Use-Case Diagram
4. Sequence Diagram

The sequence diagram will illustrate UC-03: querying a parcel's environmental-observation history.

## 9. Implementation Priorities

The first priority is to create a consistent spatial database and demonstrate its operation using documented data and SQL queries.

Additional interfaces and automated processing may be considered after the required database, diagrams and queries are complete.
