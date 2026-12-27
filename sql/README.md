# PostgreSQL and PostGIS implementation

Create an empty PostgreSQL database with a role that can install the PostGIS
extension, or have an administrator enable PostGIS first. From the repository
root, run these files in order.

```sh
psql -d harran_water -v ON_ERROR_STOP=1 -f sql/01_schema.sql
psql -d harran_water -v ON_ERROR_STOP=1 -f sql/02_demo_data.sql
psql -d harran_water -v ON_ERROR_STOP=1 -f sql/03_queries.sql
```

The first script creates the nine tables from the ER diagram in the `harran`
schema. Parcel geometries and station locations use EPSG:32637.
Convert input polygons with `ST_Multi` and reproject them if needed.
Parcel areas are computed in square metres from the stored geometry.

The demo script adds 200 synthetic rows per table and 399 environmental
observations. The geometries, acquisitions and measurements are fictional.
The five queries cover parcel history, area-weighted ETa, an ETa threshold,
station proximity and irrigation volume by provenance. The area in Q-02 is
the full area of parcels with valid observations in that acquisition.
ETa is a daily rate in mm/day. Irrigation volume is stored in cubic metres.

## Import documented Landsat metadata

The repository includes `data/landsat_acquisitions.csv` with three real Landsat
8/9 Collection 2 Level-2 scenes returned by the Element 84 Earth Search STAC
catalogue for the Harran area (38.8°–39.1° E, 36.7°–37.1° N) in July 2025. Each
row links to its catalogue item. For additional scenes use the same column
order and ISO dates.

```csv
product_id,satellite,sensor,acquisition_date,processing_level,cloud_cover_pct,source_reference
```

Use the original product identifier, `Landsat 8` or `Landsat 9` for the
platform, and a catalogue URL or specific source identifier for
`source_reference`. Leave cloud cover empty if missing. Then run:

```sh
psql -d harran_water -v ON_ERROR_STOP=1 -f sql/04_import_landsat.sql
```

The import lists the observed scene records from the CSV. Parcel-level SEBAL
results require matching parcel codes and Landsat product IDs plus their
associated quality and provenance fields.

## View a query in QGIS

Connect QGIS to the same PostgreSQL database, then open DB Manager and run
Q-03 from `03_queries.sql` with `harran, public` on the search path.
Load the result as a layer with `observation_id` as the unique ID and `geom`
as the geometry column.

## Stage 3 verification

The scripts were exercised in a clean PostgreSQL-compatible PGlite database
with the PostGIS extension. Running the demo script twice preserved table
counts. The three catalogue records imported and appeared in the observed
acquisition query. These are scene metadata; the ETa and irrigation results
below come from the synthetic demonstration dataset.

| Query | Returned rows |
|---|---:|
| Q-01 Parcel history | 2 |
| Q-02 Area-weighted ETa | 190 |
| Q-03 ETa above 5.5 mm/day | 58 |
| Q-04 Parcels within 750 m | 4 |
| Q-05 Irrigation totals by parcel and provenance | 200 |

The CSV was loaded using PostgreSQL COPY through the test runtime. The
documented psql workflow uses its client-side copy command. The original Stage 3 QGIS desktop display and the exported map were examined separately in QGIS (see map below). The revised portal visualization uses the static snapshot.

## Stage 3 map

Run `sql/05_qgis_view.sql` to recreate the `harran.high_eta_parcels` view.
Add that view and `harran.agricultural_parcel` to QGIS. The
[exported map](../outputs/Harran_Stage3_ETa_Map.pdf) shows the 58 synthetic
parcels above the threshold out of 200 synthetic parcels.

## Revised GIS decision-support portal

The old synthetic grid and ministry-only analyses above are preserved. From the repository root (using **psql** because of the client-side copy command):

```bash
psql -d harran_water -f sql/01_schema.sql
psql -d harran_water -f sql/02_demo_data.sql
psql -d harran_water -f sql/04_import_landsat.sql
psql -d harran_water -f sql/08_portal_demo.sql
psql -d harran_water -f sql/09_portal_queries.sql
psql -d harran_water -f sql/10_export_portal.sql
```

08 imports the selected source components from the committed CSV and adds MAP-* records; it does not remove SYN-* records. 09 installs the five views and prints example results. 10 exports them to portal/data.js. In pgAdmin use SQL 09 after running the loader in psql. In QGIS, load agricultural_parcel and filter parcel_code LIKE 'MAP-%'; join observations by parcel code using portal_q1 and select a date. A browser can open portal/index.html without a database or internet connection.

The shipped snapshot was independently built by SQLite plus GDAL/GEOS using the same five view definitions (scripts/build_snapshot.py). Run with system Python and GDAL. The equivalent PostGIS export scripts provide an alternative reproducible workflow; the published revised snapshot was verified using SQLite/GDAL.

### Static deployment

The root index redirects to portal/. In the repository's Settings → Pages, choose Deploy from a branch, main, /(root), then Save. Expected URL: https://azrasugec.github.io/GMT352-Harran-Water-Management/portal/ . No server API or secret is necessary. Local fallback: open portal/index.html directly.
