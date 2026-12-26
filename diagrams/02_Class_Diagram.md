# Class Diagram

This conceptual class diagram describes the main objects, their responsibilities and their associations.

The operations represent proposed application or analysis functions. They are not automatically implemented database methods.

```mermaid
classDiagram
    class WaterManagementUnit {
        +int unitId
        +String unitCode
        +String unitName
        +Geometry geom
        +summariseETa(date)
    }

    class AgriculturalParcel {
        +int parcelId
        +String parcelCode
        +Geometry geom
        +float areaM2
        +calculateArea()
        +getObservationHistory(startDate, endDate)
    }

    class Crop {
        +int cropId
        +String cropCode
        +String cropName
    }

    class ParcelCrop {
        +int parcelCropId
        +Date startDate
        +Date endDate
        +validatePeriod()
    }

    class SatelliteAcquisition {
        +int acquisitionId
        +String productId
        +String satellite
        +Date acquisitionDate
        +float cloudCoverPct
        +validateMetadata()
    }

    class EnvironmentalObservation {
        +int observationId
        +float etaMmDay
        +float ndvi
        +float lstC
        +int validPixelCount
        +String qualityFlag
        +String dataOrigin
        +boolean syntheticInputs
        +validateValues()
        +isUsable()
    }

    class MeteorologicalStation {
        +int stationId
        +String stationCode
        +String locationType
        +Geometry geom
        +getDailyObservations(startDate, endDate)
    }

    class MeteorologicalObservation {
        +int meteoId
        +Date observationDate
        +float airTemperatureC
        +float relativeHumidityPct
        +float windSpeedMS
        +float precipitationMm
        +float solarRadiationMjM2Day
        +String qualityFlag
        +validateValues()
    }

    class IrrigationEvent {
        +int irrigationId
        +Date eventDate
        +float waterVolumeM3
        +String irrigationMethod
        +String dataOrigin
        +validateVolume()
    }

    class WaterAnalysisService {
        +getParcelHistory(parcelId, startDate, endDate)
        +compareUnits(acquisitionDate)
        +findHighETaParcels(acquisitionDate, threshold)
        +findNearbyParcels(stationId, distanceM)
        +summariseIrrigation(startDate, endDate)
    }

    class GISDashboard {
        +selectParcel(code)
        +selectDate(date)
        +filterThreshold(value)
        +filterRadius(metres)
        +downloadCSV()
    }
    class PublishedSnapshot {
        +parcelGeometry
        +queryResults
    }
    GISDashboard ..> PublishedSnapshot : reads
    WaterAnalysisService ..> PublishedSnapshot : prepares

    WaterManagementUnit "1" -- "0..*" AgriculturalParcel : contains
    AgriculturalParcel "1" -- "0..*" ParcelCrop : has
    Crop "1" -- "0..*" ParcelCrop : identifies
    AgriculturalParcel "1" -- "0..*" EnvironmentalObservation : has
    SatelliteAcquisition "1" -- "0..*" EnvironmentalObservation : provides
    MeteorologicalStation "1" -- "0..*" MeteorologicalObservation : records
    AgriculturalParcel "1" -- "0..*" IrrigationEvent : receives

    WaterAnalysisService ..> AgriculturalParcel : queries
    WaterAnalysisService ..> WaterManagementUnit : compares
    WaterAnalysisService ..> EnvironmentalObservation : analyses
    WaterAnalysisService ..> MeteorologicalStation : uses locations
    WaterAnalysisService ..> MeteorologicalObservation : retrieves
    WaterAnalysisService ..> IrrigationEvent : summarises

    style WaterManagementUnit fill:#142E36,stroke:#00D4E8,color:#E5FBFF,stroke-width:2px
    style AgriculturalParcel fill:#142E36,stroke:#00D4E8,color:#E5FBFF,stroke-width:2px
    style Crop fill:#193326,stroke:#52E08C,color:#E8FFF0,stroke-width:2px
    style ParcelCrop fill:#193326,stroke:#52E08C,color:#E8FFF0,stroke-width:2px
    style SatelliteAcquisition fill:#2D2140,stroke:#B780FF,color:#F3E9FF,stroke-width:2px
    style EnvironmentalObservation fill:#2D2140,stroke:#B780FF,color:#F3E9FF,stroke-width:2px
    style MeteorologicalStation fill:#192B43,stroke:#53A5FF,color:#E9F3FF,stroke-width:2px
    style MeteorologicalObservation fill:#192B43,stroke:#53A5FF,color:#E9F3FF,stroke-width:2px
    style IrrigationEvent fill:#3A2A1B,stroke:#FFAE52,color:#FFF2E2,stroke-width:2px
    style WaterAnalysisService fill:#3B2039,stroke:#FF70C5,color:#FFE8F7,stroke-width:3px
```

## Colour Legend

| Colour | Class Group |
|---|---|
| Turquoise | Water-management units and agricultural parcels |
| Green | Crops and cultivation periods |
| Purple | Satellite acquisitions and environmental observations |
| Blue | Meteorological stations and observations |
| Orange | Irrigation events |
| Pink | Analysis service |

## Responsibilities

- WaterManagementUnit represents a management area and supports unit-level summaries.
- AgriculturalParcel represents a field and provides access to its geometry and observation history.
- Crop describes a crop type.
- ParcelCrop connects parcels and crops for defined cultivation periods.
- SatelliteAcquisition describes the source satellite scene.
- EnvironmentalObservation stores parcel-level ETa, NDVI and surface-temperature estimates.
- MeteorologicalStation represents a physical station or a clearly identified gridded-data location.
- MeteorologicalObservation stores daily meteorological information.
- IrrigationEvent represents a parcel-based irrigation record.
- WaterAnalysisService represents the analysis functions implemented through SQL and the offline reference execution. GISDashboard reads a static snapshot in the browser; it does not connect directly to the database.

## Multiplicity

- 1 means exactly one.
- 0..* means zero or many.
- Each parcel belongs to one management unit.
- Each environmental observation belongs to one parcel and one acquisition.
- Each cultivation record links one parcel and one crop.
- Each irrigation event belongs to one parcel.
- Each meteorological observation belongs to one station or source location.

## Design Notes

This diagram presents selected attributes for readability. The ER diagram provides the more detailed database structure.

WaterAnalysisService is a service class, not an additional database table.

Solid lines represent associations. Dashed arrows represent dependencies.

Meteorological observations are compared with parcel observations through date and spatial queries. No permanent parcel-to-station assignment is assumed.

Provenance fields documented in the ER diagram apply to the database entities even where omitted from this conceptual view.
