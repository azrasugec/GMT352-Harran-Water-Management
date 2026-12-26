-- Run from repository root with psql, AFTER 01_schema.sql and 02_demo_data.sql.
-- An additive, repeatable seed; never replaces SYN-* records or original ministry data.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL search_path = harran, public;
CREATE TEMP TABLE portal_input (n integer PRIMARY KEY, component_id integer, unit_no integer, geometry_json text) ON COMMIT DROP;
\copy portal_input FROM 'data/portal_components.csv' CSV HEADER
CREATE TEMP TABLE portal_geom ON COMMIT DROP AS
SELECT n, component_id, unit_no, ST_Multi(ST_SetSRID(ST_GeomFromGeoJSON(geometry_json),32637))::geometry(MultiPolygon,32637) AS geom
FROM portal_input;
INSERT INTO water_management_unit(unit_code,unit_name,geom,data_origin,source_reference)
SELECT 'MAP-U'||unit_no, 'Example unit '||unit_no, ST_Multi(ST_Union(geom)), 'synthetic','Portal grouping of source components (not official units)'
FROM portal_geom GROUP BY unit_no ON CONFLICT(unit_code) DO NOTHING;
INSERT INTO agricultural_parcel(unit_id,parcel_code,geom,data_origin,source_reference)
SELECT u.unit_id, 'MAP-'||lpad(g.n::text,3,'0'), g.geom,'derived','FB_A0_DISSOLVE.gpkg component '||g.component_id||'; centimetre-rounded'
FROM portal_geom g JOIN water_management_unit u ON u.unit_code='MAP-U'||g.unit_no ON CONFLICT(parcel_code) DO NOTHING;
INSERT INTO crop(crop_code,crop_name,data_origin,source_reference)
VALUES ('MAP-C0','Cotton','synthetic','Portal scenario'),('MAP-C1','Maize','synthetic','Portal scenario'),('MAP-C2','Wheat','synthetic','Portal scenario')
ON CONFLICT(crop_code) DO NOTHING;
INSERT INTO parcel_crop(parcel_id,crop_id,start_date,end_date,data_origin,source_reference)
SELECT p.parcel_id,c.crop_id,DATE '2025-05-01',DATE '2025-09-30','synthetic','Portal scenario'
FROM portal_geom g JOIN agricultural_parcel p ON p.parcel_code='MAP-'||lpad(g.n::text,3,'0')
JOIN crop c ON c.crop_code='MAP-C'||(g.n%3)
WHERE NOT EXISTS (SELECT 1 FROM parcel_crop pc WHERE pc.parcel_id=p.parcel_id AND pc.start_date=DATE '2025-05-01');
INSERT INTO satellite_acquisition(product_id,satellite,sensor,acquisition_date,processing_level,cloud_cover_pct,data_origin,source_reference)
SELECT 'SYN-MAP-'||j,CASE WHEN j%2=0 THEN 'Landsat 9' ELSE 'Landsat 8' END,'OLI/TIRS',DATE '2025-07-15'+(j-1)*8,'L2',NULL,'synthetic','Illustrative dates, not actual imagery'
FROM generate_series(1,3) j ON CONFLICT(product_id) DO NOTHING;
INSERT INTO environmental_observation(parcel_id,acquisition_id,eta_mm_day,ndvi,lst_c,valid_pixel_count,quality_flag,processing_method,synthetic_inputs,data_origin,source_reference)
SELECT p.parcel_id,a.acquisition_id,
CASE WHEN (g.n+j)%19=0 THEN NULL ELSE (28+(g.n*7+j*9)%42)/10.0 END,
CASE WHEN (g.n+j)%19=0 THEN NULL ELSE (28+(g.n*3+j*7)%53)/100.0 END,
CASE WHEN (g.n+j)%19=0 THEN NULL ELSE 26+(g.n*3+j*2)%15 END,
NULL,CASE WHEN (g.n+j)%19=0 THEN 'cloud_affected' ELSE 'valid' END,'Synthetic formula; not SEBAL',true,'synthetic','Portal scenario'
FROM portal_geom g JOIN agricultural_parcel p ON p.parcel_code='MAP-'||lpad(g.n::text,3,'0')
CROSS JOIN generate_series(1,3) j JOIN satellite_acquisition a ON a.product_id='SYN-MAP-'||j
ON CONFLICT(parcel_id,acquisition_id) DO NOTHING;
INSERT INTO meteorological_station(station_code,station_name,location_type,geom,data_origin,source_reference)
VALUES ('MAP-REF','Illustrative reference point','synthetic',ST_SetSRID(ST_MakePoint(499108.15,4074904.74),32637),'synthetic','Chosen map centre; not a real station')
ON CONFLICT(station_code) DO NOTHING;
INSERT INTO meteorological_observation(station_id,observation_date,air_temperature_c,relative_humidity_pct,wind_speed_m_s,precipitation_mm,solar_radiation_mj_m2_day,quality_flag,data_origin,source_reference)
SELECT s.station_id,DATE '2025-07-15'+(j-1)*8,33+j,40+j,2+j*0.2,0,24+j,'valid','synthetic','Portal scenario'
FROM meteorological_station s CROSS JOIN generate_series(1,3) j WHERE s.station_code='MAP-REF' ON CONFLICT(station_id,observation_date) DO NOTHING;
INSERT INTO irrigation_event(parcel_id,event_date,water_volume_m3,irrigation_method,data_origin,source_reference)
SELECT p.parcel_id,DATE '2025-07-12'+(j-1)*8,round((p.area_m2*(8+(g.n+j)%9)/1000)::numeric,2),'example','synthetic','Portal scenario'
FROM portal_geom g JOIN agricultural_parcel p ON p.parcel_code='MAP-'||lpad(g.n::text,3,'0') CROSS JOIN generate_series(1,3) j
WHERE NOT EXISTS (SELECT 1 FROM irrigation_event i WHERE i.parcel_id=p.parcel_id AND i.event_date=DATE '2025-07-12'+(j-1)*8 AND i.source_reference='Portal scenario');
COMMIT;
