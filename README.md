# Harran Plain | GIS Agricultural Water Management

**GMT 352 · Hacettepe University · Geomatics Engineering · Azra Sugeç (2220674062)**  
Instructor: Dr. Berk Anbaroğlu

[![Open GIS decision support](https://img.shields.io/badge/OPEN-GIS%20DECISION%20SUPPORT-176D58?style=for-the-badge)](https://azrasugec.github.io/GMT352-Harran-Water-Management/portal/) [![Final report](https://img.shields.io/badge/READ-FINAL%20REPORT-286A88?style=for-the-badge)](docs/Final_Report.md)

[Study area](#study-area) · [Mini-world](#mini-world) · [Requirements](#requirements) · [Design diagrams](#design-diagrams) · [Portal queries](#portal-queries) · [Previous results](#previous-database-demonstrations-stage-3)

| Source-derived example geometry | Observation history | Data model | GIS analysis |
| :---: | :---: | :---: | :---: |
| **200** components · 2,983.84 ha | **600** synthetic observations · 3 dates | **9** entities | **5** portal queries |

## Project overview

A read-only GIS decision-support prototype for farmers, agricultural engineers, water managers and other interested users in the Harran Plain. Select a field and date, view ETa, NDVI and surface temperature, explore thematic layers and query results, compare management units and review applied irrigation records.

![GIS decision-support analysis: real source geometry with illustrative ETa](outputs/Harran_Portal_Summary.jpg)

**Real geometry, synthetic measurements.** Source-derived components are not verified cadastral parcel IDs. All portal ETa, NDVI, temperature, crops, weather, irrigation and grouping values are illustrative; ETa is not calculated from SEBAL here. No actual irrigation recommendation is made. The online portal reads a static SQL-shaped snapshot, not a live database.

If GitHub Pages is not enabled yet, download the repository and open `portal/index.html` directly. See [deployment and execution](sql/README.md).

## Study area

Harran Plain, Şanlıurfa, Türkiye. Spatial calculations use WGS 84 / UTM 37N (EPSG:32637). The supplied dissolved GPKG contains 7,434 components. The new prototype uses 200 valid components, selected near 38.99° E, 36.82° N, with source areas 2–30 ha. Selection is reproducible in [select_parcels.py](scripts/select_parcels.py). Raw GPKG and ownership attributes are not published; source sharing terms should be verified.

![Harran source geometry overview](outputs/Harran_Parcel_Boundaries.jpg)

## Mini-world

Each example parcel belongs to one example water-management unit. Crop history, satellite acquisition, environmental observations and irrigation events connect to the parcel, while meteorological stations and records supply spatial and temporal context. The revised portal uses four illustrative units, three simulated acquisition dates and an illustrative reference point. The nine-table database also retains the previous synthetic dataset and three real Landsat catalogue records.

| Actor | Role |
|---|---|
| Farmer / visitor | Inspect anonymous parcels and ETa trends on the map |
| Agricultural engineer | Investigate NDVI, temperature, ETa and irrigation records |
| Water manager | Compare units and threshold results |
| GIS / remote sensing specialist | Validate source geometries, prepare satellite-derived products |
| Researcher | Compare dates, export results |
| Database administrator | Maintain database and publish query snapshot |

[Mini-world and stakeholders](docs/06_Mini_World_and_Stakeholders.md) · [Problem definition](docs/01_Problem_Definition.md) · [Legal and ethical aspects](docs/04_Legal_and_Ethical_Aspects.md)

## Requirements

<details>
<summary><strong>Functional requirements · FR-01 to FR-09</strong></summary>

| ID | Requirement |
|---|---|
| FR-01 | Store agricultural parcel geometries and non-identifying codes |
| FR-02 | Associate each parcel with a water-management unit |
| FR-03 | Store Landsat 8/9 acquisition metadata |
| FR-04 | Store parcel-linked ETa observations; future inputs may be SEBAL-derived |
| FR-05 | Store NDVI and land-surface temperature |
| FR-06 | Store meteorological observations |
| FR-07 | Store synthetic or permitted irrigation records |
| FR-08 | Distinguish observed, derived and synthetic provenance |
| FR-09 | Interactive read-only GIS map, parcel and date selection, five query results and CSV export |

</details>

<details>
<summary><strong>Business rules and acceptance criteria</strong></summary>

| Rule | Acceptance check |
|---|---|
| Unique identifiers; one unit per parcel | PK/FK and invalid-record checks |
| Valid EPSG:32637 geometry | 200 valid selected components; area/distance checks |
| Unique parcel/date observation and quality flags | 600 rows, 190 valid per date; missing excluded |
| Provenance separated | Real geometry / synthetic observations labelled |
| ETa not irrigation requirement | Independent threshold and volume displays |
| Anonymous read-only access | No private owner data or credentials |

[Full FRs and NFRs](docs/05_Requirements_Part_I.md) · [BRs, ACs and use cases](docs/07_Requirements_Part_II.md)

</details>

## Design diagrams

<details>
<summary><strong>ER diagram · nine related entities</strong></summary>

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
<summary><strong>Class diagram · domain and dashboard</strong></summary>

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

    class GISDashboard {
        +selectParcel(code)
        +selectDate(date)
        +filterThreshold(value)
        +filterRadius(metres)
        +downloadCSV()
    }
    class PublishedSnapshot {
        +parcelGeometry
        +queryResults
    }
    GISDashboard ..> PublishedSnapshot : reads
    WaterAnalysisService ..> PublishedSnapshot : prepares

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

<details>
<summary><strong>Use-case diagram · user roles</strong></summary>

```mermaid
flowchart LR
    F["Farmer / public visitor"]
    E["Agricultural engineer / researcher"]
    W["Water manager"]
    G["GIS specialist / database administrator"]
    subgraph Portal["Public GIS decision support"]
        P1(["P-01 Select parcel and date"])
        P2(["P-02 Compare management units"])
        P3(["P-03 Filter ETa threshold"])
        P4(["P-04 Query nearby polygons"])
        P5(["P-05 Inspect irrigation"])
        C(["Download results CSV"])
    end
    subgraph Offline["Controlled preparation"]
        I(["Import and validate geometry"])
        D(["Generate observations and publish snapshot"])
    end
    F --> P1
    F --> P3
    F --> P5
    E --> P1
    E --> P4
    E --> C
    W --> P2
    W --> P3
    W --> P5
    G --> I
    G --> D
```

[Full diagram notes](diagrams/03_Use_Case_Diagram.md)

</details>

<details>
<summary><strong>Sequence diagram · parcel history</strong></summary>

```mermaid
sequenceDiagram
    actor A as GIS administrator
    participant DB as PostGIS
    participant S as Static site
    actor U as Farmer or visitor
    participant B as Browser
    A->>DB: Load geometry and synthetic records
    A->>DB: Execute P-01 to P-05 views
    DB-->>A: Query outputs
    A->>S: Publish geometry and query snapshot
    U->>B: Open GIS dashboard
    B->>S: Request HTML and data
    S-->>B: Static query snapshot
    U->>B: Click parcel and select date
    B->>B: Filter observations by code and date
    alt Valid ETa
        B-->>U: Map, values and line chart
    else Missing or invalid observation
        B-->>U: Show missing and exclude from mean
    end
    U->>B: Request CSV
    B-->>U: Download filtered result
```

[Full diagram notes](diagrams/04_Sequence_Diagram.md)

</details>

## Portal queries

| Query | Dashboard action | Initial result (15 July 2025 unless noted) |
|---|---|---|
| P-01 | Select parcel / view history | MAP-001 ETa 4.4 → 5.3 → 6.2 mm/day |
| P-02 | Compare management units | 4 area-weighted means; overall 4.62 mm/day |
| P-03 | Adjust ETa threshold | 63 above 5.5; 127 at or below; 10 invalid |
| P-04 | Reference point radius | 7 within 750 m; nearest 277.68 m |
| P-05 | July applied irrigation | 200 totals; 1,079,539.67 m³ synthetic |

[Portal SQL seed](sql/08_portal_demo.sql) · [Five SQL views](sql/09_portal_queries.sql) · [Export SQL](sql/10_export_portal.sql) · [Result verification](tests/portal_summary.json)

The new snapshot was produced by executing the five view definitions in SQLite using GDAL/GEOS for metric geometry operations. PostGIS scripts are supplied for reproduction, not claimed executed on the student's server. The previous PostGIS/QGIS results below remain separately accessible.

## SDGs and literature

SDG 6.4 (water-use efficiency and water stress) is the principal alignment, complemented by SDG 2.4. The prototype demonstrates parcel-level evidence, not official SDG indicators. Karatas et al. (2009), *Agricultural Water Management*, used SEBAL and water-supply context to compare water-user associations. This inspired the unit-level ETa and irrigation query structure. [SDG analysis](docs/02_SDG_Alignment.md) · [Scopus article and literature review](docs/03_Literature_Review.md)

## Implementation and deployment

PostgreSQL/PostGIS model, QGIS, GDAL, SQL, JavaScript, HTML and CSS. Run the old schema/seed and new portal scripts in sequence; open the static site locally or through GitHub Pages. For Pages select **Settings → Pages → Deploy from a branch → main / (root) → Save** if not already enabled. [Detailed instructions](sql/README.md)

## Project schedule

- 8 December: problem definition, SDGs, requirements I.
- 15 December: requirements II and four diagrams.
- 22 December: database realization, five queries, QGIS.
- 26 December: revised GIS portal, selected source geometry and related queries.
- 27 December: final report submission (maximum 10 pages).

[Editable final report draft](docs/Final_Report.md)

## Previous database demonstrations (Stage 3)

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

The old sequence image documents the Stage 3 query; the revised sequence diagram is in the design section above.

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

