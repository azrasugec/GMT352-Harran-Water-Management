CREATE OR REPLACE VIEW harran.high_eta_parcels AS
SELECT
    o.observation_id,
    p.parcel_code,
    a.acquisition_date,
    o.eta_mm_day,
    o.data_origin,
    p.geom
FROM harran.environmental_observation AS o
JOIN harran.agricultural_parcel AS p USING (parcel_id)
JOIN harran.satellite_acquisition AS a USING (acquisition_id)
WHERE a.acquisition_date = DATE '2025-07-15'
  AND o.quality_flag = 'valid'
  AND o.eta_mm_day > 5.5;
