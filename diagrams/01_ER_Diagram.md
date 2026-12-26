# Entity–Relationship Diagram

The database contains eight main entities and one associative entity, Parcel_Crop.

```mermaid
erDiagram
    WATER_MANAGEMENT_UNIT ||--o{ AGRICULTURAL_PARCEL : contains
    AGRICULTURAL_PARCEL ||--o{ PARCEL_CROP : has
    CROP ||--o{ PARCEL_CROP : cultivated_as
    AGRICULTURAL_PARCEL ||--o{ ENVIRONMENTAL_OBSERVATION : has
    SATELLITE_ACQUISITION ||--o{ ENVIRONMENTAL_OBSERVATION : provides
    METEOROLOGICAL_STATION ||--o{ METEOROLOGICAL_OBSERVATION : records
    AGRICULTURAL_PARCEL ||--o{ IRRIGATION_EVENT : receives

    WATER_MANAGEMENT_UNIT {
        int unit_id PK
        string unit_code UK
        string unit_name
        geometry geom
        string data_origin
        string source_reference
    }

    AGRICULTURAL_PARCEL {
        int parcel_id PK
        int unit_id FK
        string parcel_code UK
        geometry geom
        float area_m2
        string data_origin
        string source_reference
    }

    CROP {
        int crop_id PK
        string crop_code UK
        string crop_name
        string data_origin
        string source_reference
    }

    PARCEL_CROP {
        int parcel_crop_id PK
        int parcel_id FK
        int crop_id FK
        date start_date
        date end_date
        string data_origin
        string source_reference
    }

    SATELLITE_ACQUISITION {
        int acquisition_id PK
        string product_id UK
        string satellite
        string sensor
        date acquisition_date
        string processing_level
        float cloud_cover_pct
        string data_origin
        string source_reference
    }

    ENVIRONMENTAL_OBSERVATION {
        int observation_id PK
        int parcel_id FK
        int acquisition_id FK
        float eta_mm_day
        float ndvi
        float lst_c
        int valid_pixel_count
        string quality_flag
        string processing_method
        boolean synthetic_inputs
        string data_origin
        string source_reference
    }

    METEOROLOGICAL_STATION {
        int station_id PK
        string station_code UK
        string station_name
        string location_type
        geometry geom
        string data_origin
        string source_reference
    }

    METEOROLOGICAL_OBSERVATION {
        int meteo_id PK
        int station_id FK
        date observation_date
        float air_temperature_c
        float relative_humidity_pct
        float wind_speed_m_s
        float precipitation_mm
        float solar_radiation_mj_m2_day
        string quality_flag
        string data_origin
        string source_reference
    }

    IRRIGATION_EVENT {
        int irrigation_id PK
        int parcel_id FK
        date event_date
        float water_volume_m3
        string irrigation_method
        string data_origin
        string source_reference
    }

    style WATER_MANAGEMENT_UNIT fill:#142E36,stroke:#00D4E8,color:#E5FBFF,stroke-width:2px
    style AGRICULTURAL_PARCEL fill:#142E36,stroke:#00D4E8,color:#E5FBFF,stroke-width:2px
    style CROP fill:#193326,stroke:#52E08C,color:#E8FFF0,stroke-width:2px
    style PARCEL_CROP fill:#193326,stroke:#52E08C,color:#E8FFF0,stroke-width:2px
    style SATELLITE_ACQUISITION fill:#2D2140,stroke:#B780FF,color:#F3E9FF,stroke-width:2px
    style ENVIRONMENTAL_OBSERVATION fill:#2D2140,stroke:#B780FF,color:#F3E9FF,stroke-width:2px
    style METEOROLOGICAL_STATION fill:#192B43,stroke:#53A5FF,color:#E9F3FF,stroke-width:2px
    style METEOROLOGICAL_OBSERVATION fill:#192B43,stroke:#53A5FF,color:#E9F3FF,stroke-width:2px
    style IRRIGATION_EVENT fill:#3A2A1B,stroke:#FFAE52,color:#FFF2E2,stroke-width:2px
```

## Colour Legend

| Colour | Entity Group |
|---|---|
| Turquoise | Water-management units and agricultural parcels |
| Green | Crops and cultivation periods |
| Purple | Satellite acquisitions and environmental observations |
| Blue | Meteorological stations and observations |
| Orange | Irrigation events |

## Relationship Rules

- Each parcel belongs to exactly one water-management unit.
- A management unit may contain zero or many parcels.
- Parcel_Crop represents the many-to-many relationship between parcels and crops and records cultivation periods.
- Each environmental observation belongs to one parcel and one satellite acquisition.
- A parcel-acquisition pair must be unique.
- Each meteorological observation belongs to one station.
- A station-date pair must be unique for daily meteorological observations.
- Each irrigation event belongs to one parcel.

## Spatial and Temporal Rules

- Parcel and management-unit geometries use EPSG:32637 and polygon or multipolygon geometry.
- Meteorological locations use point geometry in the same coordinate reference system.
- Gridded meteorological source locations are identified through location_type and are not described as physical stations.
- Meteorological and environmental observations may be compared using dates and spatial proximity. No permanent parcel-station assignment is assumed.
- Cultivation end dates must not precede start dates.

## Data Provenance

The data_origin field distinguishes observed, derived and synthetic records.

The source_reference field documents the dataset or source.

The synthetic_inputs field identifies environmental estimates based partly or entirely on synthetic inputs.

## Additional Constraints

- NDVI must be between -1 and 1.
- Irrigation volume must be positive.
- Parcel area must be positive.
- Relative humidity and cloud-cover percentage must be between 0 and 100.
- Missing measurements are stored as NULL.
- Product identifiers assigned to synthetic acquisitions must be clearly marked as synthetic.
- Synthetic crop entries, stations and management units are demonstration records and do not represent verified real-world features.

## Portal realization

The revised portal reuses all nine entities without changing cardinalities. The 200 selected source-derived component geometries are loaded as MAP-* parcel records; four synthetic management groups use MAP-U* codes. EnvironmentalObservations connect to three simulated acquisition records; the original real catalogue records remain separate. Portal views P-01–P-05 are derived query outputs, not extra entities. No user/owner table is required for anonymous read-only access.
