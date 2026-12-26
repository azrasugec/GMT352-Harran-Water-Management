# Problem Definition

## GIS-based agricultural water management decision support for the Harran Plain

Farmers and agricultural stakeholders need an accessible way to understand spatial and temporal variation in agricultural water consumption. Satellite-derived actual evapotranspiration (ETa), crop conditions, meteorological observations and irrigation records are often stored separately; a map-linked platform can make these data easier to interpret.

The project integrates parcel geometries, environmental observations and water-management records in a PostgreSQL/PostGIS design and a public, read-only GIS dashboard. Users select an example field and date, inspect its ETa, NDVI and land-surface temperature, review historical observations and compare units or nearby fields. Threshold filtering supports further investigation, not a diagnosis of water stress or an automatic irrigation instruction.

## Study area and demonstration scope

Harran Plain, Şanlıurfa, Türkiye. The revised demonstration selects 200 valid polygon components from the supplied dissolved GeoPackage, using a reproducible spatial sampling rule near 38.99° E, 36.82° N. They receive anonymous example codes; no ownership information is retained. The source layer has dissolved boundaries, so components are not verified individual legal parcels. Three example dates, crop labels, ETa, NDVI, temperature, weather, water-management groupings and irrigation volumes are synthetic. Existing real Landsat catalogue metadata are retained separately.

The future operational method would import validated SEBAL estimates from Landsat imagery, aggregate raster values to field geometry and combine them with measured meteorology, irrigation, rainfall and crop information. The course demonstration does **not** run SEBAL or issue irrigation prescriptions. The dashboard uses a static query snapshot, not a live database API.

## Expected benefit

- Farmers and visitors: clear map, parcel history and comparisons.
- Agricultural engineers: inspect quality, ETa, vegetation and temperature.
- Water managers: compare area-weighted ETa and applied irrigation by area.
- GIS specialists/researchers: reproduce spatial selection, query logic and results.

SDG 6.4 is the main alignment; the system can support investigation of agricultural water consumption but cannot itself compute official national indicators. See [SDG alignment](02_SDG_Alignment.md) and [literature](03_Literature_Review.md).
