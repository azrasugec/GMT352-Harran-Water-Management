# Sequence Diagram

## UC-03 – Query Parcel History by Date Range

This sequence diagram describes how an agricultural engineer or researcher retrieves environmental observations for a selected parcel and date range.

The interaction follows UC-03 in `docs/07_Requirements_Part_II.md`.

![Q-01 sequence diagram showing the parcel history request, validation, database query and returned result](../outputs/Harran_Q01_Sequence.jpg)

<details>
<summary>Mermaid source</summary>

```text
sequenceDiagram
    actor User as Agricultural Engineer / Researcher
    participant Entry as Query Entry Point
    participant Service as WaterAnalysisService
    participant DB as PostgreSQL / PostGIS

    rect rgb(24, 53, 88)
        User->>Entry: Enter parcel code and date range
        Entry->>Service: Request parcel observation history
        Service->>Service: Validate required inputs and date order
    end

    alt Invalid input
        rect rgb(91, 30, 65)
            Service-->>Entry: Return validation message
            Entry-->>User: Explain required correction
        end
    else Valid input
        rect rgb(60, 32, 100)
            Service->>DB: Find parcel using its unique code
            DB-->>Service: Return parcel identifier or no match
        end

        alt Parcel not found
            rect rgb(91, 30, 65)
                Service-->>Entry: Return parcel-not-found message
                Entry-->>User: Display parcel-not-found message
            end
        else Parcel found
            rect rgb(15, 76, 79)
                Service->>DB: Join observations and acquisitions
                Service->>DB: Filter by parcel, date range and quality
                Service->>DB: Order results by acquisition date
                DB-->>Service: Return matching records
            end

            alt No qualifying observations
                rect rgb(86, 58, 24)
                    Service-->>Entry: Return empty result with explanation
                    Entry-->>User: Display no qualifying observations
                end
            else Qualifying observations found
                rect rgb(24, 78, 55)
                    Service->>Service: Format values, units, quality and provenance
                    Service-->>Entry: Return chronological observation history
                    Entry-->>User: Present table or query result
                end
            end
        end
    end
```

</details>

## Participants

| Participant | Responsibility |
|---|---|
| Agricultural Engineer / Researcher | Selects a parcel and date range and reviews the results |
| Query Entry Point | Accepts query parameters and presents results through a script, SQL workflow or QGIS |
| WaterAnalysisService | Represents the analysis functions implemented through SQL and Python |
| PostgreSQL / PostGIS | Stores and retrieves parcel, acquisition and environmental-observation records |

## Preconditions

- The database schema has been created.
- Parcel, satellite-acquisition and environmental-observation records have been loaded.
- Required primary keys and foreign keys are valid.
- The query runs through an authorised database connection.
- Quality flags and default analytical inclusion rules are documented.

## Main Success Flow

1. The user provides a parcel code, start date and end date.
2. The query entry point passes the request to the analysis function.
3. The function checks that required inputs are present and dates are valid.
4. The function checks that the end date does not precede the start date.
5. The database resolves the parcel code to a parcel identifier.
6. The function requests environmental observations linked to that parcel.
7. The database joins environmental observations with satellite acquisitions to obtain acquisition dates.
8. Records are filtered by the inclusive date range and documented quality rules.
9. Cloud-affected or otherwise unreliable observations are excluded from default analytical results.
10. Matching records are ordered by acquisition date.
11. The results are presented with measurement units, quality information and data provenance.

## Expected Output

The result may include:

- Parcel code.
- Acquisition date.
- Satellite-acquisition identifier.
- Daily actual evapotranspiration in mm/day.
- NDVI as a dimensionless value.
- Land-surface temperature in degrees Celsius.
- Number of valid pixels, where available.
- Quality flag.
- Data origin.
- Synthetic-input indicator.
- Processing method and source reference.

Missing measurement values remain NULL. They are not replaced with zero.

Observed, derived and synthetic information remains distinguishable in the output. Derived observations based on synthetic inputs are explicitly identifiable.

## Alternative Flows

### Invalid Input

If a required parameter is missing, a date is invalid or the end date precedes the start date, the function returns a validation message.

The observation query is not executed until the inputs are corrected.

### Parcel Not Found

If the parcel code does not match an existing parcel, the function returns a parcel-not-found message.

### No Qualifying Observations

If the parcel exists but no observations satisfy the date range and quality filters, the function returns an empty result with an explanation.

An empty result does not mean that evapotranspiration was zero.

### Database Execution Failure

If the database connection or query fails, the workflow reports an execution error rather than presenting an empty result as a successful query.

Database credentials are not included in user-facing output.

## Postconditions

- The user receives either an interpretable observation history or an explanatory message.
- Stored database records are unchanged.
- Quality and provenance information remain available for interpreting the results.

## Scientific Interpretation

- ETa represents estimated actual evapotranspiration.
- ETa does not directly represent irrigation-water application.
- High ETa alone does not establish irrigation inefficiency or water stress.
- Irregular satellite-date ETa values are not directly summed to claim seasonal consumption without a documented temporal-integration method.

## Implementation Notes

The query entry point is conceptual. It may be implemented through a parameterised Python script, a SQL workflow or QGIS.

WaterAnalysisService represents analysis functions rather than an additional database table or a required standalone server.

The course implementation does not require a web interface, farmer login system or automatic SEBAL processing.

## Requirement Traceability

| Requirement | Representation in This Workflow |
|---|---|
| FR-04 – Evapotranspiration Observations | Retrieval of parcel-level ETa |
| FR-05 – Environmental Indicators | Retrieval of NDVI and land-surface temperature |
| FR-08 – Data Provenance | Inclusion of origin and synthetic-input information |
| FR-09 – Data-Quality Information | Quality filtering and quality metadata |
| FR-10 – Temporal Queries | Filtering by acquisition date range |
| FR-15 – Historical Analysis | Chronological parcel observations |
| BR-06 – Environmental Observations | Joining observations to parcels and acquisitions |
| BR-07 – Units | Explicit measurement units |
| BR-10 – Data Provenance | Distinguishable observed, derived and synthetic information |
| BR-11 – Quality and Missing Data | Default quality filtering and preservation of NULL values |
| BR-12 – Scientific Interpretation | Limits on interpreting ETa results |
| Q-01 – Parcel Observation History | Main demonstration query |
