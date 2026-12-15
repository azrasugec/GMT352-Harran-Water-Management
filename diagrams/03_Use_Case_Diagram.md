# Use-Case Diagram

This diagram presents the main actors and intended functions of the agricultural water-management decision-support system.

The eight core use cases follow the definitions in `docs/07_Requirements_Part_II.md`.

GitHub-compatible Mermaid notation is used to represent actors, use cases and the system boundary.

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

## Actor Responsibilities

| Actor | Main Responsibilities | Use Cases |
|---|---|---|
| GIS and Remote-Sensing Specialist | Import parcel geometries and manage satellite and derived observation records | UC-01, UC-02 |
| Agricultural Engineer | Examine parcel history, identify high-ETa observations and review meteorological conditions | UC-03, UC-05, UC-07 |
| Researcher | Investigate historical environmental observations and meteorological conditions | UC-03, UC-07 |
| Water-Management Specialist | Compare management units and review irrigation records | UC-04, UC-06 |
| Database Administrator | Maintain database integrity, constraints, access permissions and backups | UC-08 |
| Farmer | Receive or view information for an authorised parcel | UC-09 |

## Core Use Cases

### UC-01 – Import Parcel Geometries

**Main actor:** GIS and Remote-Sensing Specialist.

The actor imports parcel geometries and associates each parcel with a water-management unit.

The import process checks the coordinate reference system, geometry validity, parcel identifiers and required relationships.

**Expected output:** Valid parcel records stored in PostGIS using EPSG:32637.

### UC-02 – Register Satellite Acquisitions and Derived Observations

**Main actor:** GIS and Remote-Sensing Specialist.

The actor registers Landsat 8/9 acquisition metadata and imports parcel-level ETa, NDVI and land-surface-temperature observations.

Each environmental observation is linked to one parcel and one acquisition. Data provenance, processing information and quality flags are recorded.

**Expected output:** Linked acquisition and environmental-observation records.

### UC-03 – Query Parcel History by Date Range

**Main actors:** Agricultural Engineer and Researcher.

The actor selects a parcel and a date range.

The system retrieves the corresponding environmental observations and acquisition dates in chronological order.

Unreliable observations are excluded from default analytical results. Provenance and quality information remain available for interpretation.

**Expected output:** Date-ordered ETa, NDVI and land-surface-temperature observations with units and provenance information.

### UC-04 – Compare Management Units

**Main actor:** Water-Management Specialist.

The actor selects an acquisition date and management units.

The system calculates area-weighted mean ETa using parcels with valid observations. It also reports the parcel area represented by those observations.

Real-data results and results involving synthetic inputs are distinguished.

**Expected output:** Comparable management-unit summaries with valid observed area and data provenance.

### UC-05 – Identify Parcels Above an ETa Threshold

**Main actor:** Agricultural Engineer.

The actor selects a date and an ETa threshold in mm/day.

The system retrieves parcels with valid ETa observations above the selected threshold.

**Expected output:** Parcel identifiers, ETa values and geometries suitable for display in QGIS.

High ETa alone does not establish irrigation inefficiency or water stress.

### UC-06 – Review Irrigation Events

**Main actor:** Water-Management Specialist.

The actor selects parcels and a date range.

The system retrieves irrigation events and calculates total recorded irrigation volume per parcel.

Observed and synthetic records are reported separately.

**Expected output:** Irrigation-event records and volume totals in cubic metres.

ETa is not treated as the volume of irrigation water applied.

### UC-07 – Examine Meteorological Conditions

**Main actors:** Researcher and Agricultural Engineer.

The actor selects a meteorological station or gridded source location and a date range.

The system retrieves daily meteorological observations with their units, quality flags and provenance.

**Expected output:** Date-ordered meteorological records.

Gridded source locations are distinguished from physical measurement stations.

### UC-08 – Maintain Database Integrity

**Main actor:** Database Administrator.

The actor manages database structure, constraints, permissions and backups.

The database enforces primary keys, foreign keys, unique observation combinations and measurement-value constraints.

**Expected output:** A consistent database with documented integrity checks.

## Additional Conceptual Use Case

### UC-09 – View Authorised Parcel Information

**Main actor:** Farmer.

The farmer may receive parcel-level environmental information through an authorised information-sharing process.

**Expected output:** Information restricted to an authorised parcel.

This use case documents the intended stakeholder interaction described in the mini-world. A farmer login interface and operational parcel-authorisation service are outside the course implementation scope.

## Implementation Boundary

The course implementation demonstrates the core use cases through:

- PostgreSQL/PostGIS tables and constraints.
- Python data-import and synthetic-data-generation scripts.
- SQL queries.
- QGIS visualisations.

Actors represent intended responsibilities. The diagram does not imply that a complete application interface or role-based user system has already been implemented.

Automatic irrigation control, official water allocation and real-time SEBAL processing are outside the system boundary.

## Traceability

| Use Case | Related Requirements or Rules | Demonstration |
|---|---|---|
| UC-01 | FR-01, FR-02; BR-02, BR-03 | Parcel import and geometry checks |
| UC-02 | FR-03, FR-04, FR-05, FR-08, FR-09; BR-05, BR-06, BR-10, BR-11 | Acquisition and observation import |
| UC-03 | FR-10, FR-15 | Q-01: Parcel Observation History |
| UC-04 | FR-13 | Q-02: Management-Unit Comparison |
| UC-05 | FR-14 | Q-03: ETa Threshold Query |
| UC-06 | FR-07; BR-09 | Q-05: Irrigation Summary |
| UC-07 | FR-06, FR-10; BR-08 | Meteorological retrieval; Q-04 supports spatial proximity analysis |
| UC-08 | NFR-02; BR-01 | Constraint and referential-integrity checks |
| UC-09 | Mini-world actor definition; NFR-04 | Conceptual stakeholder interaction only |

## Design Notes

- The GIS and remote-sensing responsibilities are represented by one combined actor, consistent with the mini-world.
- UC-01 to UC-08 are the core use cases defined in Requirements Part II.
- UC-09 records the limited farmer interaction already described in the mini-world.
- Stakeholder organisations are not automatically represented as direct system actors.
- Actor associations indicate participation, not the order of operations.
- The sequence diagram documents the detailed interaction order for UC-03.
