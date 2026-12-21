SET search_path = harran, public;

-- Q-01: Selected parcel's valid observation history.
SELECT p.parcel_code, a.acquisition_date, a.product_id, o.eta_mm_day, o.ndvi, o.lst_c,
       o.data_origin, o.synthetic_inputs
FROM environmental_observation o
JOIN agricultural_parcel p USING (parcel_id)
JOIN satellite_acquisition a USING (acquisition_id)
WHERE p.parcel_code = 'SYN-002'
  AND a.acquisition_date BETWEEN DATE '2025-07-01' AND DATE '2025-08-01'
  AND o.quality_flag = 'valid'
ORDER BY a.acquisition_date, a.product_id;

-- Q-02: Area-weighted daily ETa. Keep acquisitions and provenance distinct.
SELECT u.unit_code, a.product_id, o.data_origin, o.synthetic_inputs,
       SUM(o.eta_mm_day * p.area_m2) / SUM(p.area_m2) AS weighted_eta_mm_day,
       SUM(p.area_m2) AS represented_area_m2
FROM environmental_observation o
JOIN agricultural_parcel p USING (parcel_id)
JOIN water_management_unit u USING (unit_id)
JOIN satellite_acquisition a USING (acquisition_id)
WHERE a.acquisition_date = DATE '2025-07-15'
  AND o.quality_flag = 'valid' AND o.eta_mm_day IS NOT NULL
GROUP BY u.unit_code, a.product_id, o.data_origin, o.synthetic_inputs
ORDER BY u.unit_code, a.product_id;

-- Q-03: Parcels above a daily ETa threshold. The geometry is available for QGIS.
SELECT o.observation_id, p.parcel_code, a.product_id, o.eta_mm_day,
       o.data_origin, o.synthetic_inputs, p.geom
FROM environmental_observation o
JOIN agricultural_parcel p USING (parcel_id)
JOIN satellite_acquisition a USING (acquisition_id)
WHERE a.acquisition_date = DATE '2025-07-15'
  AND o.quality_flag = 'valid' AND o.eta_mm_day > 5.5
ORDER BY o.eta_mm_day DESC, o.observation_id;

-- Q-04: Distance from a meteorological point to the nearest point on each parcel.
SELECT p.parcel_id, p.parcel_code, p.data_origin, p.geom,
       ST_Distance(p.geom, s.geom) AS distance_m
FROM meteorological_station s
JOIN agricultural_parcel p ON ST_DWithin(p.geom, s.geom, 750)
WHERE s.station_code = 'SYN-001'
ORDER BY distance_m, p.parcel_id;

-- Q-05: Irrigation volumes, grouped separately by provenance.
SELECT p.parcel_code, i.data_origin, SUM(i.water_volume_m3) AS total_water_m3
FROM irrigation_event i
JOIN agricultural_parcel p USING (parcel_id)
WHERE i.event_date BETWEEN DATE '2025-07-01' AND DATE '2025-07-31'
GROUP BY p.parcel_code, i.data_origin
ORDER BY p.parcel_code, i.data_origin;
