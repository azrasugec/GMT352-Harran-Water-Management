# Mini-World, Actors and Stakeholders

## 1. Mini-World Definition

The mini-world represents an agricultural water-management and monitoring environment in the Harran Plain, Türkiye.

The system focuses on agricultural parcels, water-management units, Landsat 8/9 satellite observations, meteorological measurements, SEBAL-derived environmental observations and irrigation records.

Each agricultural parcel is located within a water-management unit. A parcel can have multiple environmental observations and irrigation records at different dates.

Landsat 8/9 satellite acquisitions provide the remote-sensing data used to derive actual evapotranspiration, NDVI and land-surface-temperature values. Meteorological observations provide additional environmental information required for interpreting evapotranspiration conditions.

The system connects spatial, temporal and attribute information in a relational spatial database. It allows users to compare parcels, observation dates and water-management units.

The system is designed as a decision-support environment. It does not automatically operate irrigation infrastructure or determine official water allocations.

## 2. Geographical Scope

The geographical scope of the system is the Harran Plain in Şanlıurfa, Türkiye.

Agricultural parcels and water-management units will be represented by polygon geometries. Meteorological stations may be represented by point geometries.

The proposed coordinate reference system is:

**WGS 84 / UTM Zone 37N – EPSG:32637**

This coordinate reference system is appropriate for storing and analysing the project data in metric units.

## 3. Temporal Scope

The database design will support multiple observation dates and years.

The system may include Landsat 8/9 acquisitions and derived observations from 2021–2025. However, only data that can legally be used and shared within this course project will be included.

Artificial records will also be generated to demonstrate the database design and queries.

## 4. Main Entities

The mini-world contains the following main entities:

### 4.1 Water Management Unit

Represents an irrigation or water-management region containing multiple agricultural parcels.

### 4.2 Agricultural Parcel

Represents an agricultural field with a unique identifier, geometry, area and management-unit relationship.

### 4.3 Crop

Represents the crop type associated with a parcel during a defined growing period.

### 4.4 Satellite Acquisition

Represents a Landsat 8 or Landsat 9 observation, including acquisition date, satellite, sensor, product identifier and cloud information.

### 4.5 Environmental Observation

Represents parcel-based values derived from satellite observations, including ETa, NDVI and land-surface temperature.

### 4.6 Meteorological Station

Represents the location and basic information of a meteorological observation station.

### 4.7 Meteorological Observation

Represents date-based measurements such as air temperature, wind speed, humidity, precipitation and solar radiation.

### 4.8 Irrigation Event

Represents an irrigation or water-supply record associated with a parcel and date.

## 5. Main Relationships

The main relationships in the mini-world are:

- One water-management unit contains many agricultural parcels.
- One agricultural parcel belongs to one water-management unit.
- One agricultural parcel may have many crop records over time.
- One crop may be cultivated in many parcels.
- One satellite acquisition produces many environmental observations.
- One agricultural parcel has many environmental observations.
- One meteorological station records many meteorological observations.
- One agricultural parcel may have many irrigation events.
- One observation date may contain measurements for many parcels.
- Environmental observations may be interpreted together with meteorological observations from corresponding dates.

## 6. Actors

Actors directly interact with the proposed system.

### 6.1 Water-Management Specialist

The water-management specialist can:

- View agricultural parcels and management units.
- Compare ETa values between management units.
- Examine artificial or permitted water-supply records.
- Identify areas requiring additional investigation.
- Generate summary query results.

### 6.2 Agricultural Engineer

The agricultural engineer can:

- View parcel-based ETa, NDVI and land-surface-temperature values.
- Compare crop and environmental conditions.
- Analyse temporal changes.
- Evaluate observations together with meteorological information.

### 6.3 GIS and Remote-Sensing Specialist

The GIS and remote-sensing specialist can:

- Add and update spatial data.
- Manage satellite-acquisition records.
- Import derived remote-sensing observations.
- Check coordinate reference systems.
- Review data-quality and cloud information.
- Produce maps from query results.

### 6.4 Researcher

The researcher can:

- Query historical records.
- Compare different dates and years.
- Export non-confidential analysis results.
- Study spatial and temporal patterns.

### 6.5 Database Administrator

The database administrator can:

- Create and maintain database tables.
- Manage primary-key and foreign-key relationships.
- Control user access.
- Validate imported data.
- Manage backups and database performance.

### 6.6 Farmer

The farmer is a limited system actor who may:

- View information related to an authorised parcel.
- Review parcel-level environmental conditions.
- Receive general decision-support information.

The farmer cannot access personal or confidential information belonging to other users.

## 7. Stakeholders

Stakeholders may use, manage or be affected by the system.

### 7.1 Farmers

Farmers may benefit from parcel-level information about crop and water-consumption conditions.

### 7.2 Water User Associations

Water User Associations may use management-unit summaries to investigate water distribution and irrigation performance.

### 7.3 State Hydraulic Works

The State Hydraulic Works may benefit from regional information supporting water-resource planning and monitoring.

### 7.4 Ministry of Agriculture and Forestry

The ministry may use agricultural and environmental information for sustainable agricultural planning.

### 7.5 Municipalities and Local Authorities

Local authorities may use spatial information for environmental and regional planning.

### 7.6 Universities and Researchers

Researchers may use non-confidential observations and query results for agricultural water-management studies.

### 7.7 System Administrators

System administrators are responsible for database security, maintenance and data integrity.

## 8. How the System Serves Different Stakeholders

| Stakeholder | Information Needed | System Support |
|---|---|---|
| Farmers | Parcel conditions | Parcel-level ETa, NDVI and temperature information |
| Water User Associations | Management-unit performance | Spatial and temporal summary queries |
| Agricultural engineers | Crop and environmental conditions | Integrated parcel and observation records |
| Water managers | Water-consumption patterns | ETa and water-supply comparisons |
| GIS specialists | Spatial-data management | PostGIS geometries and spatial queries |
| Researchers | Historical and spatial patterns | Date-based and location-based queries |
| Administrators | Reliable database operation | Constraints, access control and documentation |

## 9. Assumptions

The initial system design is based on the following assumptions:

- Parcel geometries are available or can be represented using artificial sample polygons.
- Landsat acquisition metadata can be legally used.
- ETa, NDVI and land-surface-temperature values can be associated with parcels.
- Artificial irrigation records will be clearly labelled.
- Real personal information will not be stored.
- The system provides decision support and does not replace field observations.
- ETa will not be interpreted as the amount of irrigation water applied.

## 10. Limitations

The initial implementation will not include:

- Real-time satellite-data processing.
- Automatic SEBAL processing inside the database.
- Direct control of irrigation infrastructure.
- Official water-allocation decisions.
- Complete farmer-registration information.
- A complete operational web or mobile application.
- Confidential data from external projects.
