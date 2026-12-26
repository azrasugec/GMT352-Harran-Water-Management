# Literature Review

## Selected Scopus-Indexed Article

Karatas, B. S., Akkuzu, E., Unal, H. B., Asik, S., and Avci, M. (2009). Using satellite remote sensing to assess irrigation performance in Water User Associations in the Lower Gediz Basin, Turkey. *Agricultural Water Management*, 96(6), 982–990.

DOI: https://doi.org/10.1016/j.agwat.2009.01.010

The article was published in *Agricultural Water Management*, a journal indexed in Scopus.

## Purpose of the Study

The study assessed the irrigation performance of ten Water User Associations in the Lower Gediz Basin in western Türkiye during the 2004 irrigation season.

Its main purpose was to demonstrate how satellite remote sensing and evapotranspiration information could be used to evaluate the performance of irrigation systems.

## Data and Method

The researchers estimated potential and actual evapotranspiration using the Surface Energy Balance Algorithm for Land (SEBAL) and NOAA-16 satellite imagery.

They evaluated irrigation performance using five indicators:

- Overall consumed ratio
- Relative water supply
- Depleted fraction
- Crop water deficit
- Relative evapotranspiration

These indicators combined remotely sensed evapotranspiration information with water-supply and crop-water-requirement information.

## Main Findings

The results showed considerable differences among the Water User Associations.

According to the seasonal averages of the performance indicators, irrigation performance was generally poor. The indicators suggested that less irrigation water was supplied to the Water User Associations than required.

The study also found that proximity to the water source could provide an advantage in obtaining irrigation water. This finding demonstrates the importance of spatial location in irrigation-performance assessment.

## Relevance to the Proposed Project

This article is directly relevant to the proposed GIS-based agricultural water-management decision-support system because it demonstrates that SEBAL-derived evapotranspiration can support irrigation-performance assessment.

Both studies use remote-sensing-based evapotranspiration information for agricultural water management. However, the selected article focuses on comparing Water User Associations, whereas the proposed project focuses on designing an integrated spatial database and supporting parcel-based and management-unit-based queries in the Harran Plain.

## Use of the Article in the System Design

The findings and methodology of the article influence the proposed system design in the following ways:

1. **Water Management Units**

   A `Water_Management_Unit` entity will be included because irrigation performance should be evaluated not only for individual parcels but also for irrigation-management areas.

2. **Evapotranspiration Observations**

   An `ET_Observation` entity will store actual evapotranspiration values together with observation date, parcel, satellite acquisition and processing-method information.

3. **Water-Supply Information**

   An `Irrigation_Event` or `Water_Supply_Record` entity will represent irrigation-water information. This is necessary because ETa alone does not indicate the amount of irrigation water supplied.

4. **Spatial Relationships**

   Parcel locations and their relationships with water-management units and irrigation infrastructure will be stored. This will allow the system to investigate whether spatial location is associated with differences in water availability.

5. **Temporal Analysis**

   Observation dates will be stored so that ETa and irrigation information can be compared between different dates and years.

6. **Performance Queries**

   The database will support queries that compare evapotranspiration, water supply and estimated water demand across parcels or management units.

## Difference from the Selected Article

The proposed project will not reproduce all five irrigation-performance indicators presented in the article unless the required input data are available.

Instead, the article will be used as a scientific basis for designing the database entities, relationships and queries. Artificial water-supply records may be used to demonstrate database functions, and these records will be clearly labelled as artificial.

## Conclusion

The selected article shows that satellite-derived evapotranspiration information becomes more useful for irrigation management when it is integrated with water-supply, crop-demand and spatial-location information.

Therefore, the proposed database will not store SEBAL outputs as isolated raster results. It will connect evapotranspiration observations with agricultural parcels, satellite acquisitions, meteorological observations, water-management units and irrigation records.

## Revision: public GIS decision support

The article's emphasis on management-area comparisons and water-supply context is reflected in P-02 (area-weighted ETa) and P-05 (irrigation totals). P-01 and P-03 provide public-facing historical and thematic views. P-04 demonstrates spatial proximity, not proximity to a verified water source. The article's bibliographic record explicitly lists Scopus indexing: [Akdeniz University AVESIS](https://avesis.akdeniz.edu.tr/yayin/41f31d54-2629-49b5-b662-b8264f400a2c/using-satellite-remote-sensing-to-assess-irrigation-performance-in-water-user-associations-in-the-lower-gediz-basin-turkey). The portal values are synthetic and do not reproduce the article's SEBAL measurements.
