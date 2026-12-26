# Use-Case Diagram

The read-only public portal provides anonymous example data. Administration and real-data preparation remain outside the browser.

```mermaid
flowchart LR
    F["Farmer / public visitor"]
    E["Agricultural engineer / researcher"]
    W["Water manager"]
    G["GIS specialist / database administrator"]
    subgraph Portal["Public GIS decision support"]
        P1(["P-01 Select parcel and date"])
        P2(["P-02 Compare management units"])
        P3(["P-03 Filter ETa threshold"])
        P4(["P-04 Query nearby polygons"])
        P5(["P-05 Inspect irrigation"])
        C(["Download results CSV"])
    end
    subgraph Offline["Controlled preparation"]
        I(["Import and validate geometry"])
        D(["Generate observations and publish snapshot"])
    end
    F --> P1
    F --> P3
    F --> P5
    E --> P1
    E --> P4
    E --> C
    W --> P2
    W --> P3
    W --> P5
    G --> I
    G --> D
```

The visitor does not need an account. Each query uses the published example snapshot, and provenance and quality are visible. A future operational platform would require authorization and validated observations.
