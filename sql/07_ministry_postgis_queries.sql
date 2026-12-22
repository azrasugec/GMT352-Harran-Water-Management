-- Import the dissolved GeoPackage layer through QGIS as
-- harran.ministry_parcels_raw, with geometry column geom and EPSG:32637.
CREATE OR REPLACE VIEW harran.ministry_parcel_components AS
SELECT part.path[1] AS component_id,
       part.geom::geometry(Polygon, 32637) AS geom
FROM harran.ministry_parcels_raw AS src
CROSS JOIN LATERAL ST_Dump(src.geom) AS part;

-- R-01: Total mapped area.
SELECT COUNT(*) AS component_count,
       ROUND((SUM(ST_Area(geom)) / 1000000.0)::numeric, 2) AS total_km2
FROM harran.ministry_parcel_components;

-- R-02: Area classes.
WITH areas AS (
    SELECT ST_Area(geom) / 10000.0 AS area_ha
    FROM harran.ministry_parcel_components
), classified AS (
    SELECT area_ha, CASE WHEN area_ha < 1 THEN 1 WHEN area_ha < 5 THEN 2
                         WHEN area_ha < 20 THEN 3 ELSE 4 END AS size_class
    FROM areas
)
SELECT CASE size_class WHEN 1 THEN '< 1 ha' WHEN 2 THEN '1–<5 ha'
                       WHEN 3 THEN '5–<20 ha' WHEN 4 THEN '≥ 20 ha' END AS area_class,
       COUNT(*) AS component_count, ROUND(SUM(area_ha)::numeric, 2) AS total_ha
FROM classified GROUP BY size_class ORDER BY size_class;

-- R-03: Largest components.
SELECT component_id, ROUND((ST_Area(geom) / 10000.0)::numeric, 2) AS area_ha, geom
FROM harran.ministry_parcel_components
ORDER BY ST_Area(geom) DESC, component_id LIMIT 5;

-- R-04: Proximity to the reference point.
WITH reference_point AS (
    SELECT ST_Transform(ST_SetSRID(ST_MakePoint(39.031, 36.863), 4326), 32637) AS geom
)
SELECT COUNT(*) AS components_within_750_m,
       ROUND(MIN(ST_Distance(c.geom, p.geom))::numeric, 2) AS nearest_distance_m
FROM harran.ministry_parcel_components AS c CROSS JOIN reference_point AS p
WHERE ST_DWithin(c.geom, p.geom, 750);

-- R-05: Mapped coverage inside the buffer.
WITH reference_point AS (
    SELECT ST_Transform(ST_SetSRID(ST_MakePoint(39.031, 36.863), 4326), 32637) AS geom
), buffer_area AS (
    SELECT ST_Buffer(geom, 1000, 30) AS geom FROM reference_point
), coverage AS (
    SELECT COALESCE(SUM(ST_Area(ST_Intersection(c.geom, b.geom))), 0) AS covered_m2
    FROM harran.ministry_parcel_components AS c CROSS JOIN buffer_area AS b
    WHERE ST_Intersects(c.geom, b.geom)
)
SELECT ROUND((c.covered_m2 / 10000.0)::numeric, 2) AS covered_ha,
       ROUND((100.0 * c.covered_m2 / ST_Area(b.geom))::numeric, 2) AS buffer_coverage_pct
FROM coverage AS c CROSS JOIN buffer_area AS b;
