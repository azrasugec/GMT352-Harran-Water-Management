BEGIN;
SET LOCAL search_path = harran, public;

-- All values and geometries below are fictional and are for demonstration.
CREATE TEMP TABLE demo_input ON COMMIT DROP AS
SELECT n, 'SYN-' || lpad(n::text, 3, '0') AS code,
       490000 + ((n - 1) % 20) * 500 AS x,
       4070000 + ((n - 1) / 20) * 500 AS y
FROM generate_series(1, 200) AS g(n);

INSERT INTO water_management_unit (unit_code, unit_name, geom, data_origin, source_reference)
SELECT code, 'Demo unit ' || n, ST_Multi(ST_MakeEnvelope(x, y, x + 480, y + 480, 32637)),
       'synthetic', '02_demo_data.sql'
FROM demo_input ON CONFLICT (unit_code) DO NOTHING;

INSERT INTO agricultural_parcel (unit_id, parcel_code, geom, data_origin, source_reference)
SELECT u.unit_id, d.code, ST_Multi(ST_MakeEnvelope(x + 20, y + 20, x + 180, y + 160 + d.n % 20, 32637)),
       'synthetic', '02_demo_data.sql'
FROM demo_input d JOIN water_management_unit u ON u.unit_code = d.code
ON CONFLICT (parcel_code) DO NOTHING;

INSERT INTO crop (crop_code, crop_name, data_origin, source_reference)
SELECT code, 'Demo crop ' || n, 'synthetic', '02_demo_data.sql'
FROM demo_input ON CONFLICT (crop_code) DO NOTHING;

INSERT INTO parcel_crop (parcel_id, crop_id, start_date, end_date, data_origin, source_reference)
SELECT p.parcel_id, c.crop_id, DATE '2025-05-01', DATE '2025-09-30', 'synthetic', '02_demo_data.sql'
FROM demo_input d JOIN agricultural_parcel p ON p.parcel_code = d.code
JOIN crop c ON c.crop_code = d.code
WHERE NOT EXISTS (
    SELECT 1 FROM parcel_crop pc WHERE pc.parcel_id = p.parcel_id
    AND pc.crop_id = c.crop_id AND pc.start_date = DATE '2025-05-01'
);

INSERT INTO satellite_acquisition
    (product_id, satellite, sensor, acquisition_date, processing_level, cloud_cover_pct, data_origin, source_reference)
SELECT code, CASE WHEN n % 2 = 0 THEN 'Landsat 8' ELSE 'Landsat 9' END,
       'OLI/TIRS', DATE '2025-07-15' + (n - 1) * 8, 'L2', n % 30, 'synthetic', '02_demo_data.sql'
FROM demo_input ON CONFLICT (product_id) DO NOTHING;

INSERT INTO environmental_observation
    (parcel_id, acquisition_id, eta_mm_day, ndvi, lst_c, valid_pixel_count,
     quality_flag, processing_method, synthetic_inputs, data_origin, source_reference)
SELECT p.parcel_id, a.acquisition_id, 3 + (d.n % 38) / 10.0,
       0.2 + (d.n % 60) / 100.0, 25 + d.n % 18, 15 + d.n % 18,
       CASE WHEN d.n % 20 = 0 THEN 'cloud_affected' ELSE 'valid' END,
       'demo formula', true, 'synthetic', '02_demo_data.sql'
FROM demo_input d JOIN agricultural_parcel p ON p.parcel_code = d.code
JOIN satellite_acquisition a ON a.product_id IN ('SYN-001', d.code)
ON CONFLICT (parcel_id, acquisition_id) DO NOTHING;

INSERT INTO meteorological_station (station_code, station_name, location_type, geom, data_origin, source_reference)
SELECT code, 'Demo location ' || n, 'synthetic', ST_SetSRID(ST_MakePoint(x + 240, y + 240), 32637),
       'synthetic', '02_demo_data.sql'
FROM demo_input ON CONFLICT (station_code) DO NOTHING;

INSERT INTO meteorological_observation
    (station_id, observation_date, air_temperature_c, relative_humidity_pct,
     wind_speed_m_s, precipitation_mm, solar_radiation_mj_m2_day, quality_flag, data_origin, source_reference)
SELECT s.station_id, DATE '2025-07-15', 25 + d.n % 12, 30 + d.n % 45,
       1 + d.n % 5, d.n % 3, 18 + d.n % 8, 'valid', 'synthetic', '02_demo_data.sql'
FROM demo_input d JOIN meteorological_station s ON s.station_code = d.code
ON CONFLICT (station_id, observation_date) DO NOTHING;

INSERT INTO irrigation_event (parcel_id, event_date, water_volume_m3, irrigation_method, data_origin, source_reference)
SELECT p.parcel_id, DATE '2025-07-12', 30 + d.n % 40, 'drip', 'synthetic', '02_demo_data.sql'
FROM demo_input d JOIN agricultural_parcel p ON p.parcel_code = d.code
WHERE NOT EXISTS (
    SELECT 1 FROM irrigation_event i WHERE i.parcel_id = p.parcel_id
    AND i.event_date = DATE '2025-07-12' AND i.source_reference = '02_demo_data.sql'
);

COMMIT;
