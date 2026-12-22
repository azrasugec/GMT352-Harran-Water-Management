# GIS-Based Agricultural Water Management Decision Support System for the Harran Plain

[Study area](#study-area) · [Mini-world](#mini-world) · [Actors and users](#actors-and-users) · [Requirements and diagrams](#requirements-and-diagrams) · [Query results](#parcel-queries-and-results)

| Database | Synthetic demonstration | Ministry geometry analysis |
| :---: | :---: | :---: |
| **9** PostGIS tables | **200** example parcels · **5** queries | **7,434** polygon components · **5** queries |

## Course Information
- University: Hacettepe University
- Department: Geomatics Engineering
- Course: GMT 352 – Geographical Information Systems
- Instructor: Dr. Berk Anbaroğlu
- Student: Azra Sugeç
- Student ID: 2220674062

## Project Overview
This project aims to design and develop a GIS-based decision support system for agricultural water management in the Harran Plain, Türkiye.

The proposed system will integrate Landsat 8/9 satellite observations, evapotranspiration estimates, meteorological data and agricultural parcel information into a spatial database.

## Data and Analysis Workflow

```mermaid
flowchart LR
    S["Synthetic demo records"] --> P["PostGIS spatial queries"]
    M["Ministry parcel geometries"] --> P
    P --> Q["SQL result tables"]
    P --> V["QGIS maps"]
    classDef demo fill:#ede9fe,stroke:#7c3aed,color:#2e1065
    classDef real fill:#cffafe,stroke:#0891b2,color:#164e63
    classDef db fill:#dbeafe,stroke:#2563eb,color:#172554
    classDef out fill:#dcfce7,stroke:#16a34a,color:#14532d
    class S demo
    class M real
    class P db
    class Q,V out
```

[Database setup](sql/README.md) · [Published query maps and charts](#parcel-queries-and-results)

## Study Area

The project focuses on the Harran Plain in Şanlıurfa, Türkiye. Parcel polygons and meteorological points are stored in **WGS 84 / UTM zone 37N (EPSG:32637)** for area and distance calculations.

![Harran Plain centered on Harran, with Ministry-supplied agricultural parcel boundaries](outputs/Harran_Parcel_Boundaries.jpg)

The blue outlines show the Ministry-supplied dissolved parcel geometry from `FB_A0_DISSOLVE.gpkg` over OpenStreetMap. This map shows the study area's parcel geometry. The ETa threshold map linked below illustrates the synthetic database demonstration.

- [Open the study area map, zoomed to the Harran Plain](https://www.openstreetmap.org/#map=12/36.8057/38.9516) · © OpenStreetMap contributors
- [Download the QGIS map of the ETa threshold query](https://raw.githubusercontent.com/azrasugec/GMT352-Harran-Water-Management/main/outputs/Harran_Stage3_ETa_Map.pdf) · 58 selected parcels out of 200 synthetic demo geometries

## Mini-World

The mini-world represents agricultural water monitoring in the Harran Plain. Each agricultural parcel belongs to one water-management unit. A parcel can have crop records, environmental observations and irrigation events on different dates. Environmental observations link the parcel to a Landsat scene, while meteorological observations are recorded by location and date. These relationships let users query parcel history, compare management units and identify parcels above an ETa threshold.

The course demonstration uses synthetic parcel geometries, ETa values and irrigation records, alongside real catalogue metadata for three Landsat 8/9 scenes.

<details>
<summary><strong>ER diagram · How the tables connect</strong></summary>

Start at **Agricultural Parcel** and follow its links to management units, environmental observations and irrigation events. PK and FK identify the keys that make the SQL joins possible.

```mermaid
erDiagram
    WATER_MANAGEMENT_UNIT ||--o{ AGRICULTURAL_PARCEL : contains
    AGRICULTURAL_PARCEL ||--o{ PARCEL_CROP : has
    CROP ||--o{ PARCEL_CROP : cultivated_as
    AGRICULTURAL_PARCEL ||--o{ ENVIRONMENTAL_OBSERVATION : has
    SATELLITE_ACQUISITION ||--o{ ENVIRONMENTAL_OBSERVATION : provides
    METEOROLOGICAL_STATION ||--o{ METEOROLOGICAL_OBSERVATION : records
    AGRICULTURAL_PARCEL ||--o{ IRRIGATION_EVENT : receives

    WATER_MANAGEMENT_UNIT {
        int unit_id PK
        string unit_code UK
        string unit_name
        geometry geom
        string data_origin
        string source_reference
    }

    AGRICULTURAL_PARCEL {
        int parcel_id PK
        int unit_id FK
        string parcel_code UK
        geometry geom
        float area_m2
        string data_origin
        string source_reference
    }

    CROP {
        int crop_id PK
        string crop_code UK
        string crop_name
        string data_origin
        string source_reference
    }

    PARCEL_CROP {
        int parcel_crop_id PK
        int parcel_id FK
        int crop_id FK
        date start_date
        date end_date
        string data_origin
        string source_reference
    }

    SATELLITE_ACQUISITION {
        int acquisition_id PK
        string product_id UK
        string satellite
        string sensor
        date acquisition_date
        string processing_level
        float cloud_cover_pct
        string data_origin
        string source_reference
    }

    ENVIRONMENTAL_OBSERVATION {
        int observation_id PK
        int parcel_id FK
        int acquisition_id FK
        float eta_mm_day
        float ndvi
        float lst_c
        int valid_pixel_count
        string quality_flag
        string processing_method
        boolean synthetic_inputs
        string data_origin
        string source_reference
    }

    METEOROLOGICAL_STATION {
        int station_id PK
        string station_code UK
        string station_name
        string location_type
        geometry geom
        string data_origin
        string source_reference
    }

    METEOROLOGICAL_OBSERVATION {
        int meteo_id PK
        int station_id FK
        date observation_date
        float air_temperature_c
        float relative_humidity_pct
        float wind_speed_m_s
        float precipitation_mm
        float solar_radiation_mj_m2_day
        string quality_flag
        string data_origin
        string source_reference
    }

    IRRIGATION_EVENT {
        int irrigation_id PK
        int parcel_id FK
        date event_date
        float water_volume_m3
        string irrigation_method
        string data_origin
        string source_reference
    }

    style WATER_MANAGEMENT_UNIT fill:#142E36,stroke:#00D4E8,color:#E5FBFF,stroke-width:2px
    style AGRICULTURAL_PARCEL fill:#142E36,stroke:#00D4E8,color:#E5FBFF,stroke-width:2px
    style CROP fill:#193326,stroke:#52E08C,color:#E8FFF0,stroke-width:2px
    style PARCEL_CROP fill:#193326,stroke:#52E08C,color:#E8FFF0,stroke-width:2px
    style SATELLITE_ACQUISITION fill:#2D2140,stroke:#B780FF,color:#F3E9FF,stroke-width:2px
    style ENVIRONMENTAL_OBSERVATION fill:#2D2140,stroke:#B780FF,color:#F3E9FF,stroke-width:2px
    style METEOROLOGICAL_STATION fill:#192B43,stroke:#53A5FF,color:#E9F3FF,stroke-width:2px
    style METEOROLOGICAL_OBSERVATION fill:#192B43,stroke:#53A5FF,color:#E9F3FF,stroke-width:2px
    style IRRIGATION_EVENT fill:#3A2A1B,stroke:#FFAE52,color:#FFF2E2,stroke-width:2px
```

[Full diagram notes](diagrams/01_ER_Diagram.md)

</details>

<details>
<summary><strong>Class diagram · What each entity stores</strong></summary>

Use this view to see the attributes of parcels, satellite acquisitions, environmental observations and the other entities.

```mermaid
classDiagram
    class WaterManagementUnit {
        +int unitId
        +String unitCode
        +String unitName
        +Geometry geom
        +summariseETa(date)
    }

    class AgriculturalParcel {
        +int parcelId
        +String parcelCode
        +Geometry geom
        +float areaM2
        +calculateArea()
        +getObservationHistory(startDate, endDate)
    }

    class Crop {
        +int cropId
        +String cropCode
        +String cropName
    }

    class ParcelCrop {
        +int parcelCropId
        +Date startDate
        +Date endDate
        +validatePeriod()
    }

    class SatelliteAcquisition {
        +int acquisitionId
        +String productId
        +String satellite
        +Date acquisitionDate
        +float cloudCoverPct
        +validateMetadata()
    }

    class EnvironmentalObservation {
        +int observationId
        +float etaMmDay
        +float ndvi
        +float lstC
        +int validPixelCount
        +String qualityFlag
        +String dataOrigin
        +boolean syntheticInputs
        +validateValues()
        +isUsable()
    }

    class MeteorologicalStation {
        +int stationId
        +String stationCode
        +String locationType
        +Geometry geom
        +getDailyObservations(startDate, endDate)
    }

    class MeteorologicalObservation {
        +int meteoId
        +Date observationDate
        +float airTemperatureC
        +float relativeHumidityPct
        +float windSpeedMS
        +float precipitationMm
        +float solarRadiationMjM2Day
        +String qualityFlag
        +validateValues()
    }

    class IrrigationEvent {
        +int irrigationId
        +Date eventDate
        +float waterVolumeM3
        +String irrigationMethod
        +String dataOrigin
        +validateVolume()
    }

    class WaterAnalysisService {
        +getParcelHistory(parcelId, startDate, endDate)
        +compareUnits(acquisitionDate)
        +findHighETaParcels(acquisitionDate, threshold)
        +findNearbyParcels(stationId, distanceM)
        +summariseIrrigation(startDate, endDate)
    }

    WaterManagementUnit "1" -- "0..*" AgriculturalParcel : contains
    AgriculturalParcel "1" -- "0..*" ParcelCrop : has
    Crop "1" -- "0..*" ParcelCrop : identifies
    AgriculturalParcel "1" -- "0..*" EnvironmentalObservation : has
    SatelliteAcquisition "1" -- "0..*" EnvironmentalObservation : provides
    MeteorologicalStation "1" -- "0..*" MeteorologicalObservation : records
    AgriculturalParcel "1" -- "0..*" IrrigationEvent : receives

    WaterAnalysisService ..> AgriculturalParcel : queries
    WaterAnalysisService ..> WaterManagementUnit : compares
    WaterAnalysisService ..> EnvironmentalObservation : analyses
    WaterAnalysisService ..> MeteorologicalStation : uses locations
    WaterAnalysisService ..> MeteorologicalObservation : retrieves
    WaterAnalysisService ..> IrrigationEvent : summarises

    style WaterManagementUnit fill:#142E36,stroke:#00D4E8,color:#E5FBFF,stroke-width:2px
    style AgriculturalParcel fill:#142E36,stroke:#00D4E8,color:#E5FBFF,stroke-width:2px
    style Crop fill:#193326,stroke:#52E08C,color:#E8FFF0,stroke-width:2px
    style ParcelCrop fill:#193326,stroke:#52E08C,color:#E8FFF0,stroke-width:2px
    style SatelliteAcquisition fill:#2D2140,stroke:#B780FF,color:#F3E9FF,stroke-width:2px
    style EnvironmentalObservation fill:#2D2140,stroke:#B780FF,color:#F3E9FF,stroke-width:2px
    style MeteorologicalStation fill:#192B43,stroke:#53A5FF,color:#E9F3FF,stroke-width:2px
    style MeteorologicalObservation fill:#192B43,stroke:#53A5FF,color:#E9F3FF,stroke-width:2px
    style IrrigationEvent fill:#3A2A1B,stroke:#FFAE52,color:#FFF2E2,stroke-width:2px
    style WaterAnalysisService fill:#3B2039,stroke:#FF70C5,color:#FFE8F7,stroke-width:3px
```

[Full diagram notes](diagrams/02_Class_Diagram.md)

</details>

## Actors and Users

| Actor | Role in the system |
|---|---|
| Water-management specialist | Compares management units and identifies parcels above an ETa threshold. |
| Agricultural engineer | Reviews crop conditions, ETa, NDVI, surface temperature and meteorological observations. |
| GIS and remote-sensing specialist | Imports geometries and scene records, checks data quality and prepares maps. |
| Researcher | Queries historical observations and compares dates or areas. |
| Database administrator | Maintains tables, relationships, data integrity and access. |
| Farmer | May view information for an authorised parcel in the conceptual design. |

<details>
<summary><strong>Use-case diagram · What each user can do</strong></summary>

Follow the links from each actor to the actions they perform, such as importing data, querying parcel history or comparing management units.

```mermaid
flowchart TB
    GIS["GIS and Remote-Sensing Specialist"]
    ENG["Agricultural Engineer"]
    RES["Researcher"]
    WM["Water-Management Specialist"]
    DBA["Database Administrator"]
    FARM["Farmer"]

    subgraph SYSTEM["Agricultural Water-Management Decision-Support System"]
        direction TB
        UC01(["UC-01: Import parcel geometries"])
        UC02(["UC-02: Register satellite acquisitions and derived observations"])
        UC03(["UC-03: Query parcel history by date range"])
        UC04(["UC-04: Compare management units"])
        UC05(["UC-05: Identify parcels above an ETa threshold"])
        UC06(["UC-06: Review irrigation events"])
        UC07(["UC-07: Examine meteorological conditions"])
        UC08(["UC-08: Maintain database integrity"])
        UC09(["UC-09: View authorised parcel information"])
    end

    GIS --- UC01
    GIS --- UC02
    ENG --- UC03
    ENG --- UC05
    ENG --- UC07
    RES --- UC03
    RES --- UC07
    WM --- UC04
    WM --- UC06
    DBA --- UC08
    FARM --- UC09

    classDef actor fill:#192B3C,stroke:#619FCB,color:#E1EDF7,stroke-width:1.5px;
    classDef data fill:#30263F,stroke:#AA86CF,color:#EEE4FA,stroke-width:1.5px;
    classDef analysis fill:#20372F,stroke:#72B69B,color:#E0F2E9,stroke-width:1.5px;
    classDef admin fill:#3C3022,stroke:#CCA66D,color:#F4E8D5,stroke-width:1.5px;
    classDef farmer fill:#3B2633,stroke:#C68DA9,color:#F6E2EC,stroke-width:1.5px;

    class GIS,ENG,RES,WM,DBA,FARM actor;
    class UC01,UC02 data;
    class UC03,UC04,UC05,UC06,UC07 analysis;
    class UC08 admin;
    class UC09 farmer;

    style SYSTEM fill:#111820,stroke:#465465,color:#C6D2DF,stroke-width:1px;
    linkStyle default stroke:#718399,stroke-width:1px;
```

[Full diagram notes](diagrams/03_Use_Case_Diagram.md)

</details>

## Stakeholders

Farmers and water user associations can use parcel summaries and management-unit comparisons. The State Hydraulic Works (DSİ), the Ministry of Agriculture and Forestry, and local authorities are potential beneficiaries for planning and monitoring. Universities and researchers can use non-confidential results for agricultural water-management studies.

## Requirements and Diagrams

| # | Requirement | How it is demonstrated |
|---|---|---|
| 1 | Store and link spatial records in PostGIS. | The ER diagram and nine-table schema connect parcels, management units, observations and irrigation records through keys. |
| 2 | Identify real and synthetic data sources. | The database includes real Landsat catalogue records and at least 200 synthetic records per demo table. The Ministry geometry is used for a separate spatial analysis. |
| 3 | Retrieve a parcel's observations by date. | Q-01 returns ETa, NDVI and surface temperature for the selected parcel and date range. |
| 4 | Compare ETa and flag parcels above an adjustable threshold. | Q-02 computes area-weighted ETa by management unit. Q-03 demonstrates a 5.5 mm/day threshold using synthetic ETa values. |
| 5 | Measure area and proximity using real geometries. | R-01–R-05 use Ministry data for area, distance and buffer intersection calculations in EPSG:32637. |
| 6 | Show spatial query results in QGIS. | The maps show the 58 synthetic parcels above the ETa threshold and 61.98 ha of Ministry geometry inside the 1 km buffer. |

<details>
<summary><strong>Functional Requirements · FR-01 to FR-08</strong></summary>

#### FR-01 – Parcel Management

The system shall store agricultural parcel geometries and non-identifying parcel codes.

#### FR-02 – Water-Management Units

The system shall associate each agricultural parcel with an appropriate water-management unit.

#### FR-03 – Satellite Acquisition Management

The system shall store information about Landsat 8/9 acquisitions, including satellite, sensor, acquisition date, product identifier and processing level.

#### FR-04 – Evapotranspiration Observations

The system shall store SEBAL-derived actual evapotranspiration observations associated with parcels and satellite acquisitions.

#### FR-05 – Environmental Indicators

The system shall store relevant environmental indicators such as NDVI and land-surface temperature.

#### FR-06 – Meteorological Observations

The system shall store meteorological observations required for evapotranspiration analysis.

#### FR-07 – Irrigation Records

The system shall store artificial or permitted irrigation and water-supply records associated with parcels or management units.

#### FR-08 – Data Provenance

The system shall record whether data are observed, derived or synthetic.

</details>

### Business Rules and Acceptance Criteria

A **business rule (BR)** defines what the system must enforce. An **acceptance criterion (AC)** states how to check that the system meets a requirement.

| Business rule | Acceptance check |
|---|---|
| **BR-01/02 · Identifiers and parcel membership.** Every table has a unique primary key. Each demo parcel belongs to exactly one management unit. | **AC-01/03.** Inspect the primary and foreign keys. An insert referencing a nonexistent management unit must be rejected. |
| **BR-03 · Valid parcel geometry.** Store valid polygonal geometry and use EPSG:32637 for metric area and distance calculations. | **AC-02.** Check the SRID and verify that `ST_IsValid` returns true for the stored geometries. |
| **BR-06/07/09 · Observation and measurement rules.** Allow one environmental observation per parcel and scene. NDVI ranges from −1 to 1, and irrigation volume must be positive. | **AC-05/06.** Attempt a duplicate parcel–scene record, an out-of-range NDVI, and a non-positive irrigation volume. Each must be rejected. |
| **BR-10/13 · Data provenance and demo records.** Distinguish observed, derived and synthetic data. Include at least 200 synthetic records per demo table and one documented real dataset. | **AC-07/08/09.** Filter by provenance, count the synthetic records per table, and query the imported Landsat catalogue records. |
| **BR-11/12 · Quality and interpretation.** Store missing measurements as NULL, exclude unreliable observations from default summaries, and record ETa and irrigation volume separately. | **AC-10/11.** Run all five demo queries. Check that flagged records are excluded and that the Q-03 result can be displayed in QGIS. |

[Requirements Part I](docs/05_Requirements_Part_I.md) · [Requirements Part II](docs/07_Requirements_Part_II.md)

Open the diagram panels under [Mini-World](#mini-world), [Actors and Users](#actors-and-users) and [Parcel Queries and Results](#parcel-queries-and-results).

## Project Objectives
- Monitor agricultural water consumption.
- Analyse spatial and temporal variations in evapotranspiration.
- Develop a relational spatial database.
- Support agricultural water management decisions through spatial queries.
- Contribute to sustainable water resource management.

## Sustainable Development Goals
- SDG 6: Clean Water and Sanitation
- SDG 2: Zero Hunger
- SDG 13: Climate Action

## Proposed Technologies
- PostgreSQL
- PostGIS
- Python
- QGIS
- Landsat 8/9
- SEBAL

## Project Schedule
- 8 December: Problem definition and initial requirements.
- 15 December: [System requirements and design diagrams](#requirements-and-diagrams).
- 22 December: Database implementation and spatial queries.
- 27 December: Final report.

## Parcel Queries and Results

Select a dataset below to view its parcel map, SQL, result table and charts.

<details>
<summary><strong>Sentetik Parseller · Synthetic parcels</strong></summary>

### Synthetic parcel map

![QGIS map of the 200 synthetic parcels, with the 58 selected ETa results highlighted](outputs/Harran_Synthetic_Parcel_Map.jpg)

### Five Demonstration Queries

<details>
<summary><strong>Sequence diagram · What happens when Q-01 runs</strong></summary>

Follow the parcel-history request from the user through input validation and the database query to the returned observations.

![Q-01 sequence diagram showing the parcel history request, validation, database query and returned result](outputs/Harran_Q01_Sequence.jpg)

[Full diagram notes](diagrams/04_Sequence_Diagram.md)

</details>

| Query | What it does | Demo result |
|---|---|---|
| Q-01 · Parcel observation history | Retrieves valid ETa, NDVI and surface temperature for parcel `SYN-002` over a date range. | 2 observations, on 15 and 23 July 2025 |
| Q-02 · Management-unit comparison | Computes area-weighted mean ETa from valid parcel observations on 15 July 2025 and reports the represented area. | 190 management-unit results |
| Q-03 · ETa threshold | Selects parcels with valid ETa above 5.5 mm/day on 15 July 2025 and returns their geometries for QGIS. | 58 parcels |
| Q-04 · Meteorological proximity | Uses `ST_DWithin` to find parcels within 750 m of the demo meteorological point and reports their distances. | 4 parcels, nearest at 99.20 m |
| Q-05 · Irrigation totals | Sums July 2025 irrigation volume by parcel and data provenance. | 200 parcel totals |

These results use the synthetic demonstration records. See [the five SQL queries](sql/03_queries.sql) and [the QGIS view](sql/05_qgis_view.sql).

![Visual summary of the five PostGIS queries on synthetic demonstration data](outputs/Harran_Query_Results_Color_Charts.jpg)

</details>

<details>
<summary><strong>Orijinal Parseller · Ministry parcel geometries</strong></summary>

### Ministry parcel map

![Harran Plain with the Ministry-supplied dissolved parcel boundaries](outputs/Harran_Parcel_Boundaries.jpg)

### Five geometry queries on Ministry data

The supplied Harran layer contains a single dissolved MultiPolygon. Its polygon components were extracted for these queries. The component count refers to pieces of the dissolved geometry. The reference point at 39.031° E, 36.863° N is a selected analysis point.

| Query | Result |
|---|---|
| R-01 · Count and mapped area | 7,434 components covering 1,681.86 km² |
| R-02 · Size distribution | 1,468 below 1 ha, 1,109 from 1 to <5 ha, 1,826 from 5 to <20 ha, and 3,031 at least 20 ha |
| R-03 · Five largest components | 638.71, 578.56, 563.34, 522.06 and 423.68 ha |
| R-04 · Distance from the reference point | 4 components within 750 m. The nearest is 588.78 m away. |
| R-05 · Coverage in a 1 km buffer | 61.98 ha of mapped geometry, covering 19.74% of the buffer |

[SQL and execution instructions](sql/06_ministry_geometry_queries.sql). Results were computed on the supplied GeoPackage using GDAL's SQLite dialect. The Ministry layer supplies geometry for these five spatial queries. Parcel-level ETa and irrigation analyses require their respective measurements.

![Charts showing the five Ministry geometry query results from pgAdmin](outputs/Harran_Ministry_Query_Results.jpg)

#### R-05 in QGIS

![QGIS map showing the 1 km buffer in red and the clipped Ministry polygons in purple](outputs/Harran_R05_Buffer_QGIS.webp)

The red outline shows the 1 km buffer. Purple marks the portions of Ministry polygons inside the buffer, covering **61.98 ha (19.74%)**. Background imagery: Google Satellite.

[PostGIS and pgAdmin queries](sql/07_ministry_postgis_queries.sql). All five results were also reproduced in pgAdmin after importing the source layer through QGIS.

</details>

## Project Status
The Stage 3 PostGIS schema, demo dataset, Landsat metadata import and five SQL queries are available in the [database implementation guide](sql/README.md).
