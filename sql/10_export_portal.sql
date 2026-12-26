-- psql -d harran_water -f sql/10_export_portal.sql (from repo root)
-- Overwrites only the generated browser snapshot; no credentials exposed.
\set ON_ERROR_STOP on
SET search_path=harran,public;
\pset tuples_only on
\pset format unaligned
\o portal/data.js
SELECT 'window.PORTAL_DATA = ' || jsonb_build_object(
'srs','EPSG:32637',
'center',jsonb_build_array(499108.15,4074904.74),
'parcels',(SELECT jsonb_agg(jsonb_build_object('code',p.parcel_code,'unit',u.unit_code,'area_m2',p.area_m2,'crop',c.crop_name,'geometry',ST_AsGeoJSON(p.geom,2,0)::jsonb) ORDER BY p.parcel_code)
 FROM agricultural_parcel p JOIN water_management_unit u USING(unit_id) JOIN parcel_crop pc USING(parcel_id) JOIN crop c USING(crop_id) WHERE p.parcel_code LIKE 'MAP-%'),
'q1',(SELECT jsonb_agg(to_jsonb(q) ORDER BY code,date) FROM portal_q1 q),
'q2',(SELECT jsonb_agg(to_jsonb(q) ORDER BY date,unit) FROM portal_q2 q),
'q3',(SELECT jsonb_agg(to_jsonb(q) ORDER BY date,code) FROM portal_q3 q),
'q4',(SELECT jsonb_agg(to_jsonb(q) ORDER BY code) FROM portal_q4 q),
'q5',(SELECT jsonb_agg(to_jsonb(q) ORDER BY code) FROM portal_q5 q)
)::text || ';';
\o
