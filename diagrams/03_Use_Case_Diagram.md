# Use-case diagram

![UML use-case diagram](Use_Case_UML.svg)

The public portal uses anonymous example data and is read-only. Actors are shown as stick figures, use cases as ellipses, and actor associations as solid lines. Preparing and publishing a snapshot includes validating source geometry (the dashed «include» dependency). GIS/database preparation is separate from public browsing. The browser reads the published static snapshot and does not execute live SQL.
