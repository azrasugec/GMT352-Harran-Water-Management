# GIS-Based Agricultural Water Management and Decision Support System for the Harran Plain

**Hacettepe University — Faculty of Engineering, Department of Geomatics Engineering**  
**GMT 352 — Geographical Information Systems | Final Project**  
**Azra Sugeç — 2220674062 | Instructor: Dr. Berk Anbaroğlu | December 2026**

## Abstract

This project designs and demonstrates a GIS-based agricultural water-management decision-support system for the Harran Plain in Şanlıurfa, Türkiye. A relational spatial database connects field geometries, crop histories, water-management units, satellite acquisitions, environmental and meteorological observations, and irrigation events. The implementation combines a nine-entity PostgreSQL/PostGIS model, synthetic database records, real Landsat catalogue metadata, a supplied real-world dissolved agricultural geometry dataset, and a read-only interactive GIS dashboard. A revised example uses 200 source-derived polygons and 600 synthetic observations on three dates. Five queries demonstrate parcel history, area-weighted ETa comparison, threshold filtering, reference-point proximity and applied irrigation totals. The prototype illustrates how GIS can make water-related information accessible; synthetic results are not operational measurements or irrigation recommendations.

## 1. Problem definition and sustainability

Agricultural water management requires location-specific information. Evapotranspiration (ETa) represents water lost through evaporation and plant transpiration; remotely sensed ETa is useful when combined with crop, weather and water-supply information. A map-linked system can make these data understandable for farmers, specialists and researchers and support investigation of differences across space and time. The project builds an integrated database and a public educational interface rather than an automated irrigation controller.

The principal alignment is UN Sustainable Development Goal 6, especially Target 6.4. Once validated observations are available, parcel-scale ETa, represented area and irrigation volumes can help investigate agricultural water consumption. Indicator 6.4.1 (water-use efficiency over time) additionally requires economic outputs and water-use data; indicator 6.4.2 (water stress) requires freshwater withdrawal, renewable resources and environmental flow requirements. With measured freshwater supply, P-05's irrigation-volume totals could support an estimate of agricultural withdrawals after accounting for conveyance losses, reuse and double counting. ETa alone is neither withdrawal nor efficiency. SDG 2.4 (sustainable agriculture) is a secondary alignment. No official indicator or real agricultural outcome is calculated from the synthetic demonstration.

## 2. Literature and design rationale

Karatas et al. (2009) examined ten water-user associations in the Lower Gediz Basin during the 2004 irrigation season. They estimated actual and potential evapotranspiration using SEBAL and NOAA-16 imagery and assessed irrigation performance using five indicators: overall consumed ratio, relative water supply, depleted fraction, crop water deficit and relative evapotranspiration. Performance was generally poor; supplied irrigation water did not meet crop requirements, and access to the source mattered. The article is listed as Scopus-indexed in the institutional bibliographic record.

Its findings inform three design choices: management units for area-based comparison, a separate irrigation-event entity rather than treating ETa as water supplied, and dated observations for spatiotemporal analysis. The prototype uses Landsat 8/9 catalogue information as the future imagery framework. Real SEBAL processing would derive surface energy balance and aggregate ETa raster pixels by valid field boundaries. The present demonstration does not calculate SEBAL; synthetic values are used to verify the system's data flow.

## 3. Study area, data and ethics

Harran Plain, Şanlıurfa, is the geographic focus. EPSG:32637 (WGS 84 / UTM 37N) is used for metric area and distance computations. The supplied Ministry-attributed GeoPackage `FB_A0_DISSOLVE.gpkg` contains one dissolved MultiPolygon with 7,434 components. Using GDAL, the revised example selects the 200 nearest valid components with source area between 2 and 30 ha to a reference location (38.99° E, 36.82° N), assigning MAP-001–MAP-200. Their total area is 2,983.84 ha. The geometry is rounded to centimetres and validated; it is not an official individual cadastral parcel identity. Four illustrative management groups are assigned by centroid quadrants.

![Figure 1. Harran study area and supplied geometry.](../outputs/Harran_Parcel_Boundaries.jpg)

| Dataset | Status and use |
|---|---|
| Selected polygon components | Real-world source-derived geometry; anonymous codes |
| Landsat catalogue records | Three real scene metadata records, retained separately |
| Observation dates, ETa, NDVI, LST | Three simulated dates; synthetic indicators, no real raster processing |
| Crop, weather, reference point, management units, applied irrigation | Synthetic demonstration |

The raw GeoPackage is not redistributed; only selected components with no ownership attributes are included. The geometry was supplied for coursework; permission for public redistribution has not been established. Under Türkiye's Law No. 6698 (KVKK), identifiable owner information requires lawful processing and protection. See https://www.kvkk.gov.tr/Icerik/6605/Personal-Data-Special-Categories-of-Personal-Data. Public access is read-only, with no credentials or private farmer information. Data origin and missing observations are visible. Users are warned that synthetic values and an arbitrary ETa threshold must not guide actual irrigation; a production system would require validated observations, soil and crop information, water supply, rainfall and appropriate authorization.

## 4. Mini-world, actors and requirements

A parcel belongs to one water-management unit. Crop records specify cultivation periods. Environmental observations connect the parcel and a dated satellite acquisition, while irrigation events record applied water. Meteorological observations are recorded for a location and date. The GIS connects area, distance, observations and dates.

| Actor / stakeholder | System service |
|---|---|
| Farmer / interested visitor | Click example parcel, view dated indicators and ETa history |
| Agricultural engineer | Review NDVI, temperature, quality and applied water |
| Water management specialist / water-user association | Compare management units and threshold results |
| GIS specialist / researcher | Validate geometry, prepare datasets, evaluate and export queries |
| Database administrator | Maintain integrity, provenance and static publication |

Other potential beneficiaries include DSİ, the Ministry of Agriculture and Forestry, local authorities and universities.

**Functional requirements:** FR-01 geometries and anonymous parcel codes; FR-02 unit association; FR-03 satellite metadata; FR-04 ETa observations; FR-05 NDVI and LST; FR-06 meteorology; FR-07 irrigation records; FR-08 provenance; FR-09 interactive GIS with date/parcel selection, query filters and CSV export.

**Business rules and acceptance criteria:** unique PKs and valid FKs; valid EPSG:32637 geometries; unique observation per parcel/acquisition; valid ranges and NULL for missing values; distinct source labels; ETa and irrigation separately reported; no confidential identities. Check schema constraints, geometry validity, row counts, valid/excluded observations, aggregate results and public interface controls. [Requirements and acceptance details](07_Requirements_Part_II.md).

## 5. Conceptual and logical design

### 5.1 Entity–relationship diagram

```mermaid
erDiagram
    WATER_MANAGEMENT_UNIT ||--o{ AGRICULTURAL_PARCEL : contains
    AGRICULTURAL_PARCEL ||--o{ PARCEL_CROP : has
    CROP ||--o{ PARCEL_CROP : identifies
    AGRICULTURAL_PARCEL ||--o{ ENVIRONMENTAL_OBSERVATION : has
    SATELLITE_ACQUISITION ||--o{ ENVIRONMENTAL_OBSERVATION : provides
    METEOROLOGICAL_STATION ||--o{ METEOROLOGICAL_OBSERVATION : records
    AGRICULTURAL_PARCEL ||--o{ IRRIGATION_EVENT : receives
```

Figure 2. Nine entities and their relationships. The relational schema uses PKs, FKs, unique constraints, metric geometry types and GiST indexes. [Complete ER diagram with attributes](../diagrams/01_ER_Diagram.md).

### 5.2 Class diagram

```mermaid
classDiagram
    class AgriculturalParcel {
      +parcelCode
      +geometry
      +areaM2
    }
    class EnvironmentalObservation {
      +etaMmDay
      +ndvi
      +lstC
      +qualityFlag
    }
    class WaterAnalysisService {
      +history()
      +compareUnits()
      +threshold()
      +nearby()
      +irrigationTotals()
    }
    class PublishedSnapshot {
      +geometry
      +queryResults
    }
    class GISDashboard {
      +selectParcel()
      +selectDate()
      +downloadCSV()
    }
    AgriculturalParcel "1" -- "0..*" EnvironmentalObservation
    WaterAnalysisService ..> AgriculturalParcel
    WaterAnalysisService ..> PublishedSnapshot
    GISDashboard ..> PublishedSnapshot
```

Figure 3. Reduced class view highlighting the portal. The [full class diagram](../diagrams/02_Class_Diagram.md) includes all domain classes.

### 5.3 Use-case diagram

![UML use-case diagram with actors and include dependency](../diagrams/Use_Case_UML.svg)

Figure 4. Public use cases and offline data preparation. [Full use-case diagram](../diagrams/03_Use_Case_Diagram.md).

### 5.4 Sequence diagram

```mermaid
sequenceDiagram
    participant DB as Spatial database
    participant S as Static snapshot
    actor U as Visitor
    participant B as Browser
    DB-->>S: Offline query export
    U->>B: Open map
    B->>S: Load query snapshot
    S-->>B: Geometry and results
    U->>B: Select parcel and date
    B->>B: Filter by code and quality
    B-->>U: Indicators and chart
```

Figure 5. Read-only dashboard sequence. [Full sequence diagram](../diagrams/04_Sequence_Diagram.md).

## 6. Database realization and GIS workflow

The original Stage 3 realization uses `01_schema.sql`, `02_demo_data.sql`, `03_queries.sql`, `04_import_landsat.sql` and the QGIS view. The synthetic seed yields at least 200 rows per each of nine tables (environmental observations: 399), with separately imported real acquisition metadata. The original five SQL queries and QGIS map are retained.

The revised portal adds 200 source-derived component records, four synthetic units, three crop labels, three simulated acquisition records, 600 synthetic environmental observations and 600 synthetic irrigation events. Three dates (15, 23, 31 July 2025) support temporal analysis. Synthetic ETa ranges from 2.8 to 6.9 mm/day. A deterministic formula creates values, and quality flags mark ten missing observations per date. The reference point is illustrative. A spatial database holds source geometry and provenance; P-01 to P-05 views provide structured outputs. A static HTML/CSS/JavaScript dashboard uses the published snapshot rather than executing remote SQL.

PostGIS reproduction instructions: run schema, legacy seed, catalogue import, portal seed (08), portal views (09), export (10). The shipped snapshot was generated by a SQLite execution of the five view definitions with GDAL/GEOS for area and distance, independently of a live PostGIS server. The original Stage 3 SQL execution and desktop maps are documented separately. The revised PostGIS scripts provide an equivalent reproducibility workflow.

## 7. Query results and decision-support prototype

| Query / interpretation | Result |
|---|---|
| P-01: Parcel history | MAP-001: 4.4, 5.3, 6.2 mm/day on three dates. |
| P-02: Unit comparison | On 15 July the four area-weighted means are 4.74, 4.50, 4.52 and 4.86 mm/day; overall 4.62. |
| P-03: ETa threshold | 15 July: 63 above 5.5, 127 at/below, 10 missing; 23 July: 64 above; 31 July: 65 above. |
| P-04: Reference proximity | Seven source components within 750 m, nearest distance 277.68 m; reference is not a real station. |
| P-05: Applied irrigation | 200 July parcel totals, 1,079,539.67 m³ synthetic. |

```sql
SET search_path = harran, public;
-- P-02: area-weighted ETa per illustrative management unit, not simple mean.
CREATE OR REPLACE VIEW portal_q2 AS
SELECT u.unit_code AS unit,q.date,COUNT(*) AS valid_count,
       SUM(q.eta*p.area_m2)/SUM(p.area_m2) AS eta,SUM(p.area_m2) AS area_m2
FROM portal_q1 q JOIN agricultural_parcel p ON p.parcel_code=q.code
JOIN water_management_unit u USING(unit_id)
WHERE q.quality='valid' AND q.eta IS NOT NULL
GROUP BY u.unit_code,q.date;

-- P-04: distance from chosen reference point to polygon; default radius 750 m.
CREATE OR REPLACE VIEW portal_q4 AS
SELECT p.parcel_code AS code,ST_Distance(p.geom,s.geom) AS distance_m,
       ST_DWithin(p.geom,s.geom,750) AS within_750
FROM agricultural_parcel p CROSS JOIN meteorological_station s
WHERE p.parcel_code LIKE 'MAP-%' AND s.station_code='MAP-REF';
```

Weighted mean ETa is the sum of each valid observation multiplied by its mapped area divided by the valid represented area. Missing values are excluded. The threshold is a user-adjustable display flag. Distance is computed from the polygon to the example reference point. Water volume is kept separate from ETa depth.

![Figure 6. Real source-derived areas, threshold distribution and example ETa history.](../outputs/Harran_Portal_Summary.jpg)

The dashboard provides date and parcel selection, zoom and pan, ETa/NDVI thematic layers, an adjustable threshold and reference radius, irrigation-volume display, indicators, charts and a result table with CSV download. The user can access public anonymous examples without authentication. Source files are in `portal/`; GitHub Pages deployment requires Pages to be enabled on the main root. Dashboard: https://azrasugec.github.io/GMT352-Harran-Water-Management/portal/ · [SQL views](../sql/09_portal_queries.sql).

The initial Stage 3 synthetic threshold query selected 58 of 200 grid parcels; this is a separate experiment and should not be confused with the new 63. The real geometry-only analyses on the full supplied source layer produced 7,434 components and a total area of 1,681.86 km², with 61.98 ha within the illustrative 1 km buffer. These results were previously reproduced in pgAdmin/QGIS. The revised snapshot's counts, distances and aggregates are recorded in [verification summary](../tests/portal_summary.json). The JavaScript DOM logic test verifies date/parcel selection, five query panels and threshold changes. These checks cover interface logic; the revised snapshot was independently verified using SQLite/GDAL.

## 8. Conclusion and limitations

The project demonstrates how a relational spatial data model and GIS interface can make agricultural water information easier to access and compare. It satisfies the design objective through nine entities, four design diagrams, synthetic realization, real-life data integration and five use-case queries. The real-source sample improves spatial realism while transparent simulation avoids claiming unsupported measurements.

Future work should replace illustrative observations with validated SEBAL-derived ETa raster products, integrate measured meteorology, soil water and crop information, observe source redistribution conditions, and implement authorized access where real private records are involved. The interface must remain a decision-support tool, not an automated irrigation prescription.

## References

1. Karatas, B. S., Akkuzu, E., Unal, H. B., Asik, S., & Avci, M. (2009). Using satellite remote sensing to assess irrigation performance in Water User Associations in the Lower Gediz Basin, Turkey. *Agricultural Water Management, 96*(6), 982–990. https://doi.org/10.1016/j.agwat.2009.01.010
2. Akdeniz University AVESIS. Institutional publication record for Karatas et al. (2009), including Scopus indexing. https://avesis.akdeniz.edu.tr/yayin/41f31d54-2629-49b5-b662-b8264f400a2c/using-satellite-remote-sensing-to-assess-irrigation-performance-in-water-user-associations-in-the-lower-gediz-basin-turkey
3. United Nations. Goal 6: Clean water and sanitation. https://sdgs.un.org/goals/goal6
4. United Nations Statistics Division. SDG Indicators Metadata Repository. https://unstats.un.org/sdgs/metadata/
5. USGS Landsat 8/9 Collection 2 Level-2 catalogue metadata, stored in [project CSV](../data/landsat_acquisitions.csv).
6. Supplied Harran agricultural geometry, FB_A0_DISSOLVE.gpkg (Ministry-attributed source; coursework-use permission, public redistribution not established).
7. Project repository: https://github.com/azrasugec/GMT352-Harran-Water-Management

