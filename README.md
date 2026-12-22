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

[Open the ER diagram for table relationships](diagrams/01_ER_Diagram.md) · [Open the class diagram for entities and attributes](diagrams/02_Class_Diagram.md)

## Actors and Users

| Actor | Role in the system |
|---|---|
| Water-management specialist | Compares management units and identifies parcels above an ETa threshold. |
| Agricultural engineer | Reviews crop conditions, ETa, NDVI, surface temperature and meteorological observations. |
| GIS and remote-sensing specialist | Imports geometries and scene records, checks data quality and prepares maps. |
| Researcher | Queries historical observations and compares dates or areas. |
| Database administrator | Maintains tables, relationships, data integrity and access. |
| Farmer | May view information for an authorised parcel in the conceptual design. |

[Open the use-case diagram to see what each actor does](diagrams/03_Use_Case_Diagram.md)

## Stakeholders

Farmers and water user associations can use parcel summaries and management-unit comparisons. The State Hydraulic Works (DSİ), the Ministry of Agriculture and Forestry, and local authorities are potential beneficiaries for planning and monitoring. Universities and researchers can use non-confidential results for agricultural water-management studies.

## Requirements and Diagrams

- [Mini-world, actors and stakeholders](docs/06_Mini_World_and_Stakeholders.md)
- [Requirements Part I](docs/05_Requirements_Part_I.md) · Functional, data and non-functional requirements
- [Requirements Part II](docs/07_Requirements_Part_II.md) · Business rules, five demonstration queries and acceptance criteria
- [ER diagram](diagrams/01_ER_Diagram.md) · [Class diagram](diagrams/02_Class_Diagram.md) · [Use-case diagram](diagrams/03_Use_Case_Diagram.md) · [Sequence diagram](diagrams/04_Sequence_Diagram.md)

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

[Open the sequence diagram for Q-01, the parcel-history query](diagrams/04_Sequence_Diagram.md)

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
