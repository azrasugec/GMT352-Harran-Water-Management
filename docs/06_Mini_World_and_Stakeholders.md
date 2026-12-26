# Mini-World, Actors and Stakeholders

In the Harran Plain an agricultural field belongs to one water-management unit; its crop records describe cultivation periods. Each field has environmental observations linked to one satellite acquisition per record, and irrigation events with dates and applied volume. Meteorological stations provide observations by date and support proximity analysis. GIS links geometry, area, time and measurements; the browser presents selected records through a read-only query snapshot.

The 200 examples are source-derived polygon components (not official parcel identities), grouped in four fictional management units. Three observation dates are simulated. The original database contains nine related entity types and the original artificial grid demonstration remains separately available.

| Actor | Role and use |
|---|---|
| Farmer / public visitor | Select anonymous example parcel, inspect ETa trends and comparison maps. No login or private ownership data. |
| Agricultural engineer | Review NDVI, temperature, data quality and example applied irrigation. |
| Water-management specialist | Compare area-weighted ETa of units, threshold and proximity results. |
| GIS / remote-sensing specialist | Import authorized geometry, validate CRS, prepare future SEBAL estimates, create maps. |
| Researcher | Filter historical observations, download query results, reproduce experiments. |
| Database administrator | Maintain keys, integrity, data provenance and controlled source imports; publish snapshot. |

## Stakeholders

Farmers, water-user associations, irrigation managers, DSİ, Ministry of Agriculture and Forestry, local authorities, universities and researchers may benefit from a future validated system. These are potential beneficiaries, not confirmed service partners. The public educational prototype cannot identify owners or authorize actual irrigation.

## Workflow

Source geometry → selection/validation → PostGIS relational schema + synthetic observations → five SQL views → static browser snapshot → interactive map, graphs and CSV.
