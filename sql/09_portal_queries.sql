-- Five reproducible queries for the portal. The views expose all relevant dates;
-- the browser filters the published snapshot, not a live database.
SET search_path = harran, public;

-- P-01: parcel history / map observations. Nulls and quality are retained.
CREATE OR REPLACE VIEW portal_q1 AS
SELECT p.parcel_code AS code,a.acquisition_date AS date,o.eta_mm_day AS eta,
       o.ndvi,o.lst_c AS lst,o.quality_flag AS quality,o.data_origin
FROM agricultural_parcel p JOIN environmental_observation o USING(parcel_id)
JOIN satellite_acquisition a USING(acquisition_id)
WHERE p.parcel_code LIKE 'MAP-%' AND a.product_id LIKE 'SYN-MAP-%';

-- P-02: area-weighted ETa per illustrative management unit, not simple mean.
CREATE OR REPLACE VIEW portal_q2 AS
SELECT u.unit_code AS unit,q.date,COUNT(*) AS valid_count,
       SUM(q.eta*p.area_m2)/SUM(p.area_m2) AS eta,SUM(p.area_m2) AS area_m2
FROM portal_q1 q JOIN agricultural_parcel p ON p.parcel_code=q.code
JOIN water_management_unit u USING(unit_id)
WHERE q.quality='valid' AND q.eta IS NOT NULL
GROUP BY u.unit_code,q.date;

-- P-03: default threshold, a visualization filter, NOT a stress diagnosis.
CREATE OR REPLACE VIEW portal_q3 AS
SELECT code,date,eta FROM portal_q1 WHERE quality='valid' AND eta>5.5;

-- P-04: distance from chosen reference point to polygon; default radius 750 m.
CREATE OR REPLACE VIEW portal_q4 AS
SELECT p.parcel_code AS code,ST_Distance(p.geom,s.geom) AS distance_m,
       ST_DWithin(p.geom,s.geom,750) AS within_750
FROM agricultural_parcel p CROSS JOIN meteorological_station s
WHERE p.parcel_code LIKE 'MAP-%' AND s.station_code='MAP-REF';

-- P-05: July applied irrigation (m³), separate from ETa (mm/day).
CREATE OR REPLACE VIEW portal_q5 AS
SELECT p.parcel_code AS code,SUM(i.water_volume_m3) AS volume_m3, i.data_origin
FROM agricultural_parcel p JOIN irrigation_event i USING(parcel_id)
WHERE p.parcel_code LIKE 'MAP-%' AND i.event_date BETWEEN '2025-07-01' AND '2025-07-31'
GROUP BY p.parcel_code,i.data_origin;

SELECT * FROM portal_q1 WHERE code='MAP-001' ORDER BY date;
SELECT * FROM portal_q2 WHERE date='2025-07-15' ORDER BY unit;
SELECT * FROM portal_q3 WHERE date='2025-07-15' ORDER BY eta DESC,code;
SELECT * FROM portal_q4 WHERE within_750 ORDER BY distance_m;
SELECT * FROM portal_q5 ORDER BY code;
