# Legal and Ethical Aspects

## 1. Data Licensing and Attribution

The project will use Landsat 8/9 data obtained from the United States Geological Survey (USGS).

USGS Landsat products are in the public domain and can be used and redistributed without restriction. Nevertheless, the dataset will be properly cited to ensure transparency and reproducibility.

The following citation will be used:

Earth Resources Observation and Science (EROS) Center. (2020). Landsat 8–9 Operational Land Imager / Thermal Infrared Sensor Level-2, Collection 2 [dataset]. U.S. Geological Survey. https://doi.org/10.5066/P9OGBGM6

The licence and terms of use of every additional dataset will be reviewed before it is downloaded, processed or shared through the GitHub repository.

## 2. Protection of Previous Project Data

The proposed system is conceptually based on previous experience with Landsat 8/9 and SEBAL. However, data, code or results belonging to another project will not be uploaded or redistributed without permission.

The GitHub repository will contain only:

- Open-access Landsat data or their properly cited derivatives.
- Newly produced results created specifically for this course project.
- Artificial records generated for database demonstration.
- Data that the student is legally permitted to share.

Restricted, confidential or externally owned project data will not be published.

## 3. Agricultural Parcel and Personal Data

Agricultural parcel geometry is not necessarily personal data by itself. However, it may become personal data when it is linked to the name, identity, address or other information of an identifiable parcel owner or farmer.

Therefore, the proposed database will not store real names, national identification numbers, contact information or other directly identifying information.

Artificial stakeholder and farmer records will be used for demonstration. If real parcel data are used, owner information will be removed or anonymised.

The project will consider the principles of Türkiye's Personal Data Protection Law No. 6698.

## 4. Data Minimisation

Only the information required for the purpose of agricultural water monitoring will be stored.

For example, the system may require:

- Parcel geometry and a non-identifying parcel code.
- Satellite acquisition date.
- ETa, NDVI and land-surface-temperature values.
- Meteorological observations.
- Water-management-unit information.
- Artificial irrigation records.

Personal information unrelated to the system's purpose will not be collected.

## 5. Artificial Data Transparency

The database will contain artificial records to satisfy the database-realisation requirements of the course.

Artificial records will be clearly labelled using a field such as:

`data_source = 'synthetic'`

Real observations will be labelled separately, for example:

`data_source = 'observed'`

Artificial irrigation events, water-supply values and crop information will not be presented as real observations from the Harran Plain.

## 6. Scientific Transparency and Reproducibility

The following information will be recorded for remotely sensed observations:

- Satellite and sensor name.
- Acquisition date.
- Processing level.
- Scene or product identifier.
- Spatial reference system.
- Processing method.
- Data source.
- Whether the record is observed, derived or artificial.

Scripts used to generate artificial records and database queries will be documented in the repository.

## 7. Accuracy and Uncertainty

SEBAL-derived evapotranspiration values are estimates and may be affected by:

- Cloud and cloud-shadow contamination.
- Satellite revisit frequency.
- Spatial resolution.
- Meteorological input quality.
- Selection of hot and cold pixels.
- Model assumptions and calibration.
- Mixed pixels near parcel boundaries.

The results will therefore not be presented as exact measurements.

## 8. Responsible Decision-Making

The system is designed as a decision-support and monitoring tool. It will not automatically determine irrigation allocations or impose decisions on farmers.

The results should be evaluated together with field observations, local agricultural knowledge, irrigation infrastructure and meteorological conditions.

Parcels will not be classified as inefficient or problematic based only on a single ETa observation.

## 9. Fairness and Potential Harm

Remote-sensing results may contain different levels of uncertainty for small parcels, mixed land-cover areas and cloudy observations.

If these limitations are ignored, some farmers or management units could be unfairly evaluated. Therefore:

- Data quality information will be stored.
- Low-quality or cloud-affected observations will be flagged.
- Comparisons will use appropriate dates and conditions.
- Uncertainty and limitations will be reported.
- Results will not be used as the sole basis for sanctions or resource restrictions.

## 10. Data Security

If the system is extended to include restricted parcel or stakeholder information, access controls and user roles should be applied.

The public GitHub repository will not contain passwords, database credentials, personal information or confidential datasets.

Environment variables or local configuration files will be used for database credentials, and these files will be excluded from GitHub.

## 11. Ethical Conclusion

The project will follow the principles of lawful data use, attribution, data minimisation, transparency, privacy protection, reproducibility and responsible interpretation.

The main ethical goal is to support sustainable agricultural water management without misrepresenting estimated or artificial data and without exposing confidential or personally identifiable information.

## Official References

- U.S. Geological Survey. Restrictions on the use or redistribution of Landsat data.  
  https://www.usgs.gov/faqs/are-there-any-restrictions-use-or-redistribution-landsat-data

- Kişisel Verileri Koruma Kurumu. Kişisel Veriler.  
  https://www.kvkk.gov.tr/Icerik/2050/Kisisel-Veriler

## Revised public prototype

Only 200 anonymous derived components from the user-supplied, Ministry-attributed dissolved geometry are included, with no source attributes or owner identities. Raw GeoPackage is not redistributed. The source geometry was supplied with coursework-use permission; permission for public redistribution has not been established. The original GeoPackage and owner attributes are excluded. Under Türkiye's Law No. 6698 (KVKK), identifiable personal information requires lawful processing and protection. Example codes and synthetic observations are not owner identities. No actual imagery, private meteorology, real irrigation records or access credentials are published. The portal explicitly identifies the mock reference point, fictional units, and synthetic measurements; users must not use its results for actual irrigation decisions.
