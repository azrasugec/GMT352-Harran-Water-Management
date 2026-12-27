# Alignment with the United Nations Sustainable Development Goals

## Primary Sustainable Development Goal

The primary Sustainable Development Goal addressed by this project is:

**SDG 6 – Clean Water and Sanitation: Ensure availability and sustainable management of water and sanitation for all.**

Agricultural production in the Harran Plain depends heavily on irrigation. Therefore, monitoring agricultural water consumption and analysing its spatial and temporal variation are important for the sustainable management of limited freshwater resources.

## Target 6.4

This project is particularly related to **Target 6.4**, which aims to increase water-use efficiency across all sectors and ensure sustainable freshwater withdrawals and supplies by 2030.

The proposed GIS-based decision-support system will integrate agricultural parcels, Landsat 8/9 observations, meteorological measurements, vegetation indicators, land-surface temperature and SEBAL-derived actual evapotranspiration estimates.

The system will support the identification of:

- Parcels with relatively high evapotranspiration values.
- Spatial and temporal variations in agricultural water consumption.
- Areas potentially requiring further investigation.
- Changes in evapotranspiration between observation dates.
- Agricultural areas where water-management practices may be improved.

## Relevant SDG Indicators

### Indicator 6.4.1 – Change in water-use efficiency over time

The system can support the assessment of water-use efficiency by providing spatial and temporal information about agricultural water consumption.

SEBAL-derived actual evapotranspiration can represent the water consumed through evaporation and plant transpiration. When ETa information is combined with agricultural production and economic data, it may contribute to more detailed water-use-efficiency assessments.

However, this project will not directly calculate the official SDG Indicator 6.4.1 because the complete calculation requires additional economic and water-use data. Instead, the proposed system will provide geospatial information that can support its assessment.

### Indicator 6.4.2 – Level of water stress

The database can help identify spatial and temporal patterns of agricultural water consumption. These patterns may support water-stress studies when combined with information about freshwater withdrawals and available freshwater resources.

P-05 sums applied irrigation volumes by parcel and month. When supplied by measured freshwater records, its totals can support estimates of agricultural withdrawals after accounting for conveyance losses, reuse and avoiding double counting. Renewable freshwater resources and environmental flow requirements are also necessary for Indicator 6.4.2. However, ETa alone does not represent total freshwater withdrawal. Therefore, the project will not claim to directly calculate the official SDG Indicator 6.4.2. It will provide supporting geospatial evidence for water-resource monitoring and decision-making.

## Secondary Sustainable Development Goals

### SDG 2 – Zero Hunger

The system may support Target 2.4 by contributing to sustainable agricultural practices. Better monitoring of crop conditions and agricultural water consumption can help stakeholders evaluate the sustainable use of water in agricultural production.

### SDG 13 – Climate Action

The system may support climate-adaptation planning by allowing stakeholders to analyse changes in evapotranspiration, vegetation conditions and surface temperature over time.

## Expected Contribution

The proposed system will not replace the official national monitoring of SDG indicators. Its contribution will be to provide a parcel-based and spatially explicit information framework for:

- Monitoring agricultural water consumption.
- Comparing different locations and observation dates.
- Identifying areas requiring detailed investigation.
- Supporting evidence-based irrigation and water-management decisions.
- Organising remote-sensing and meteorological information in an integrated spatial database.

## Official References

- United Nations. Sustainable Development Goal 6: Clean Water and Sanitation.  
  https://sdgs.un.org/goals/goal6

- United Nations Statistics Division. SDG Indicators Metadata Repository.  
  https://unstats.un.org/sdgs/metadata/

## Revised dashboard implementation

The portal presents the spatial ETa distribution and area-weighted daily ETa, along with separately labelled example water volumes. The current synthetic quantities demonstrate how an eventual evidence pipeline might contribute to SDG 6.4.1 and 6.4.2; they are not measurements of either indicator and cannot be interpreted as real water-use efficiency or water stress.
