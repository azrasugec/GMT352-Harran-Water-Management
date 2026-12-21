-- Run with psql from the repository root after placing the documented CSV
-- at data/landsat_acquisitions.csv.
BEGIN;
SET LOCAL search_path = harran, public;

CREATE TEMP TABLE landsat_import (
    product_id text NOT NULL,
    satellite text NOT NULL,
    sensor text NOT NULL,
    acquisition_date date NOT NULL,
    processing_level text NOT NULL,
    cloud_cover_pct double precision,
    source_reference text NOT NULL
) ON COMMIT DROP;

\copy landsat_import FROM 'data/landsat_acquisitions.csv' WITH (FORMAT csv, HEADER true)

INSERT INTO satellite_acquisition
    (product_id, satellite, sensor, acquisition_date, processing_level,
     cloud_cover_pct, data_origin, source_reference)
SELECT product_id, satellite, sensor, acquisition_date, processing_level,
       cloud_cover_pct, 'observed', source_reference
FROM landsat_import
ON CONFLICT (product_id) DO NOTHING;

SELECT a.product_id, a.satellite, a.acquisition_date, a.source_reference
FROM satellite_acquisition a
JOIN (SELECT DISTINCT product_id FROM landsat_import) i USING (product_id)
WHERE a.data_origin = 'observed'
ORDER BY a.acquisition_date, a.product_id;

COMMIT;
