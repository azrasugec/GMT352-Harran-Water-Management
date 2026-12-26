# Requirements – Part I

## Functional requirements

| ID | Requirement |
|---|---|
| FR-01 | Store agricultural parcel geometries and non-identifying parcel codes. |
| FR-02 | Associate each agricultural parcel with an appropriate water-management unit; example groupings are synthetic. |
| FR-03 | Store Landsat 8/9 acquisition metadata (satellite, sensor, date, product ID and processing level); distinguish simulated acquisitions. |
| FR-04 | Store parcel- and acquisition-linked actual evapotranspiration observations, including future SEBAL-derived estimates. Current portal ETa is synthetic. |
| FR-05 | Store NDVI and land-surface temperature with quality flags. |
| FR-06 | Store meteorological observations required for evapotranspiration analysis. |
| FR-07 | Store synthetic or permitted irrigation and water-supply records associated with parcels. |
| FR-08 | Record whether data are observed, derived or synthetic. |
| FR-09 | Public read-only GIS dashboard: select a parcel and date, view indicators and trends, choose layers, adjust ETa threshold/distance, compare units and export result tables. |

## Non-functional requirements

- NFR-01: Use valid geometries in EPSG:32637 for metric spatial operations.
- NFR-02: Keep stable anonymous codes and quality/provenance visible.
- NFR-03: Responsive, accessible controls; results readable on desktop and mobile.
- NFR-04: Reproducible SQL and a static browser snapshot; no credentials exposed.
- NFR-05: Do not publish farmer identities, ownership records or unapproved confidential data.

## Scope

The public prototype supports viewing anonymous examples without an account. It is not an operational irrigation controller, cadastral registry, live API or verified water recommendation platform. A production system would require authorization, approved data sharing, validated ETa and irrigation inputs, and monitoring.
