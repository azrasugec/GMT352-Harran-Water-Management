# Requirements – Part II

## Business rules and acceptance criteria

| Business rule | Acceptance criterion (test) |
|---|---|
| BR-01: Unique primary IDs and exactly one unit per parcel. | AC-01 Inspect PK/FK/unique constraints; rejection of invalid FK/duplicate IDs should be tested in PostGIS. |
| BR-02: Valid non-empty EPSG:32637 geometry; areas m² and distances m. | AC-02 Confirm 200 valid selected polygon components; calculate area and metric distance. |
| BR-03: One observation per parcel and acquisition; NDVI in [-1,1], ETa nonnegative; missing data NULL. | AC-03 Check 600 observation rows over three dates; flag missing values and exclude them from valid aggregates. |
| BR-04: Always distinguish provenance; mock locations/units and synthetic measurements must not be presented as official records. | AC-04 Source labels visible on map, charts, documentation and SQL; real scene metadata remains separate. |
| BR-05: ETa threshold is a configurable inspection filter, not a stress diagnosis; applied irrigation in m³ is not ETa in mm/day. | AC-05 Validate count and area-weighted ETa for each date; check threshold/distance filtering and show separate water volume. |
| BR-06: No private identity or database credentials in the public portal. | AC-06 Inspect static files, anonymous labels, CSV export and query views; confirm deployment only serves read-only data. |

## Use-case to query traceability

| Use case | Portal SQL view | UI |
|---|---|---|
| Inspect parcel/date | portal_q1 | Map selection, data cards and line chart |
| Compare management areas | portal_q2 | Weighted mean bar chart |
| Find high ETa | portal_q3 (default 5.5); q1 for adjustable threshold | Thematic map, donut and result list |
| Find nearby parcels | portal_q4 (default 750 m); distances for adjustable radius | Buffer and distance chart |
| Review applied irrigation | portal_q5 | Volume map, sorted bar chart, CSV |

AC-07: Legacy database realization includes 200 synthetic rows per table from sql/02_demo_data.sql. The additional portal seed is additive and uses 200 source-derived geometries, 600 synthetic observations and 600 synthetic irrigation events. The legacy and new results are separate.

The new SQL views were executed on the portable relational mirror (SQLite) with GDAL/GEOS for areas and distances; the PostGIS loading and export scripts are supplied for pgAdmin/psql replication. This is not a claim that the new SQL was run on the student's local PostgreSQL server. See [summary](../tests/portal_summary.json).
