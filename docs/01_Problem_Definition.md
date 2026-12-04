# Problem Definition

## Background

The Harran Plain is one of the most important agricultural regions in Türkiye. Agricultural production in the region depends heavily on irrigation. Therefore, the effective monitoring and management of agricultural water use are important for sustainable production and the protection of limited water resources.

Satellite remote sensing provides spatially and temporally consistent information about agricultural areas. Landsat 8 and Landsat 9 imagery can be used to derive indicators such as the Normalized Difference Vegetation Index (NDVI), Land Surface Temperature (LST), and actual evapotranspiration (ETa). The Surface Energy Balance Algorithm for Land (SEBAL) can estimate ETa by using satellite and meteorological data.

However, satellite-derived results, meteorological observations, parcel information, and water-management records may be stored in separate datasets. This makes it difficult for stakeholders to jointly query, compare, and interpret the information.

## Problem Statement

There is a need for an integrated geospatial information system that stores agricultural parcels, satellite observations, meteorological measurements, and SEBAL-based evapotranspiration estimates in a relational spatial database.

The absence of such an integrated system limits the ability to analyse spatial and temporal variations in agricultural water consumption, identify parcels with relatively high water demand, and support informed water-management decisions.

## Proposed Solution

This project proposes the design and development of a GIS-based agricultural water-management decision-support system for the Harran Plain.

The system will integrate Landsat 8/9 observations, SEBAL-based ETa estimates, meteorological data, and agricultural parcel information using PostgreSQL and PostGIS. It will support spatial, temporal, and attribute-based queries and allow stakeholders to evaluate agricultural water-use patterns.

## Aim

The main aim is to design a spatial database and decision-support framework that facilitates the monitoring and analysis of agricultural water use in the Harran Plain.

## Objectives

- Design a relational spatial database for agricultural water monitoring.
- Store and manage agricultural parcel geometries.
- Integrate Landsat 8/9 observations and SEBAL-derived ETa information.
- Store meteorological observations related to evapotranspiration estimation.
- Analyse spatial and temporal variations in ETa.
- Develop SQL and spatial queries for water-management applications.
- Support sustainable agricultural water-management decisions.

## Project Scope

The project focuses on the design and sample implementation of a geospatial database. It does not aim to develop a complete operational irrigation-control system.

The database will contain real-life Landsat 8/9-derived information together with artificial records created for database demonstration. Artificial data will be clearly identified and will not be presented as observed irrigation data.
