-- GDAL SQLite dialect. First explode the source geometry into a local polygon layer:
-- ogr2ogr -f GPKG components.gpkg "FB_A0_DISSOLVE(1).gpkg" -explodecollections -nlt POLYGON -nln components -select ""
-- Run each SELECT separately via ogrinfo components.gpkg -dialect SQLite -sql "<SELECT>"
-- Components inherit EPSG:32637. The reference point is an analysis input.

-- R-01: Component count and total mapped area.
SELECT COUNT(*) AS component_count,
       ROUND(SUM(ST_Area(geom))/1e6, 2) AS area_km2
FROM components;

-- R-02: Component counts and area by size class.
WITH areas AS (SELECT ST_Area(geom)/10000.0 AS ha FROM components),
bins AS (
    SELECT CASE WHEN ha < 1 THEN 1 WHEN ha < 5 THEN 2
                WHEN ha < 20 THEN 3 ELSE 4 END AS size_class, ha
    FROM areas
)
SELECT size_class, COUNT(*) AS component_count, ROUND(SUM(ha), 2) AS total_ha
FROM bins GROUP BY size_class ORDER BY size_class;

-- R-03: Five largest components.
SELECT fid AS component_id, ROUND(ST_Area(geom)/10000.0, 2) AS area_ha
FROM components ORDER BY ST_Area(geom) DESC, fid LIMIT 5;

-- R-04: Component proximity to the reference point, measured to polygon geometry.
WITH point AS (SELECT ST_Transform(MakePoint(39.031, 36.863, 4326), 32637) AS geom)
SELECT COUNT(*) AS component_count,
       ROUND(MIN(ST_Distance(c.geom, p.geom)), 2) AS nearest_m
FROM components c CROSS JOIN point p
WHERE ST_Distance(c.geom, p.geom) <= 750;

-- R-05: Mapped area inside a 1 km buffer around the same point.
WITH buffer AS (
    SELECT ST_Buffer(ST_Transform(MakePoint(39.031, 36.863, 4326), 32637), 1000, 30) AS geom
)
SELECT ROUND(SUM(ST_Area(ST_Intersection(c.geom, b.geom)))/10000.0, 2) AS covered_ha,
       ROUND(100*SUM(ST_Area(ST_Intersection(c.geom, b.geom)))/MAX(ST_Area(b.geom)), 2) AS covered_pct
FROM components c CROSS JOIN buffer b WHERE ST_Intersects(c.geom, b.geom);
