BEGIN;

CREATE EXTENSION IF NOT EXISTS postgis;

CREATE SCHEMA IF NOT EXISTS harran;

SET LOCAL search_path = harran, public;

CREATE TABLE IF NOT EXISTS water_management_unit (
    unit_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    unit_code text NOT NULL UNIQUE,
    unit_name text NOT NULL,
    geom geometry(MultiPolygon, 32637) NOT NULL CHECK (ST_IsValid(geom) AND NOT ST_IsEmpty(geom)),
    data_origin text NOT NULL CHECK (data_origin IN ('observed', 'derived', 'synthetic')),
    source_reference text NOT NULL
);

CREATE TABLE IF NOT EXISTS agricultural_parcel (
    parcel_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    unit_id integer NOT NULL REFERENCES water_management_unit (unit_id),
    parcel_code text NOT NULL UNIQUE,
    geom geometry(MultiPolygon, 32637) NOT NULL CHECK (ST_IsValid(geom) AND NOT ST_IsEmpty(geom)),
    area_m2 double precision GENERATED ALWAYS AS (ST_Area(geom)) STORED CHECK (area_m2 > 0),
    data_origin text NOT NULL CHECK (data_origin IN ('observed', 'derived', 'synthetic')),
    source_reference text NOT NULL
);

CREATE TABLE IF NOT EXISTS crop (
    crop_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    crop_code text NOT NULL UNIQUE,
    crop_name text NOT NULL,
    data_origin text NOT NULL CHECK (data_origin IN ('observed', 'derived', 'synthetic')),
    source_reference text NOT NULL
);

CREATE TABLE IF NOT EXISTS parcel_crop (
    parcel_crop_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    parcel_id integer NOT NULL REFERENCES agricultural_parcel (parcel_id),
    crop_id integer NOT NULL REFERENCES crop (crop_id),
    start_date date NOT NULL,
    end_date date NOT NULL,
    data_origin text NOT NULL CHECK (data_origin IN ('observed', 'derived', 'synthetic')),
    source_reference text NOT NULL,
    CHECK (end_date >= start_date)
);

CREATE TABLE IF NOT EXISTS satellite_acquisition (
    acquisition_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id text NOT NULL UNIQUE,
    satellite text NOT NULL,
    sensor text NOT NULL,
    acquisition_date date NOT NULL,
    processing_level text NOT NULL,
    cloud_cover_pct double precision,
    data_origin text NOT NULL CHECK (data_origin IN ('observed', 'derived', 'synthetic')),
    source_reference text NOT NULL,
    CHECK (satellite IN ('Landsat 8', 'Landsat 9')),
    CHECK (cloud_cover_pct BETWEEN 0 AND 100),
    CHECK (data_origin <> 'synthetic' OR product_id LIKE 'SYN-%')
);

CREATE TABLE IF NOT EXISTS environmental_observation (
    observation_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    parcel_id integer NOT NULL REFERENCES agricultural_parcel (parcel_id),
    acquisition_id integer NOT NULL REFERENCES satellite_acquisition (acquisition_id),
    eta_mm_day double precision,
    ndvi double precision,
    lst_c double precision,
    valid_pixel_count integer,
    quality_flag text NOT NULL,
    processing_method text NOT NULL,
    synthetic_inputs boolean NOT NULL,
    data_origin text NOT NULL CHECK (data_origin IN ('observed', 'derived', 'synthetic')),
    source_reference text NOT NULL,
    UNIQUE (parcel_id, acquisition_id),
    CHECK (ndvi BETWEEN -1 AND 1),
    CHECK (eta_mm_day >= 0),
    CHECK (valid_pixel_count >= 0)
);

CREATE TABLE IF NOT EXISTS meteorological_station (
    station_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    station_code text NOT NULL UNIQUE,
    station_name text NOT NULL,
    location_type text NOT NULL,
    geom geometry(Point, 32637) NOT NULL CHECK (ST_IsValid(geom) AND NOT ST_IsEmpty(geom)),
    data_origin text NOT NULL CHECK (data_origin IN ('observed', 'derived', 'synthetic')),
    source_reference text NOT NULL,
    CHECK (location_type IN ('station', 'gridded', 'synthetic'))
);

CREATE TABLE IF NOT EXISTS meteorological_observation (
    meteo_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    station_id integer NOT NULL REFERENCES meteorological_station (station_id),
    observation_date date NOT NULL,
    air_temperature_c double precision,
    relative_humidity_pct double precision,
    wind_speed_m_s double precision,
    precipitation_mm double precision,
    solar_radiation_mj_m2_day double precision,
    quality_flag text NOT NULL,
    data_origin text NOT NULL CHECK (data_origin IN ('observed', 'derived', 'synthetic')),
    source_reference text NOT NULL,
    UNIQUE (station_id, observation_date),
    CHECK (relative_humidity_pct BETWEEN 0 AND 100),
    CHECK (precipitation_mm >= 0)
);

CREATE TABLE IF NOT EXISTS irrigation_event (
    irrigation_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    parcel_id integer NOT NULL REFERENCES agricultural_parcel (parcel_id),
    event_date date NOT NULL,
    water_volume_m3 double precision NOT NULL,
    irrigation_method text NOT NULL,
    data_origin text NOT NULL CHECK (data_origin IN ('observed', 'derived', 'synthetic')),
    source_reference text NOT NULL,
    CHECK (water_volume_m3 > 0)
);

CREATE INDEX IF NOT EXISTS water_management_unit_geom_idx ON water_management_unit USING gist (geom);

CREATE INDEX IF NOT EXISTS agricultural_parcel_geom_idx ON agricultural_parcel USING gist (geom);

CREATE INDEX IF NOT EXISTS meteorological_station_geom_idx ON meteorological_station USING gist (geom);

CREATE INDEX IF NOT EXISTS satellite_acquisition_date_idx ON satellite_acquisition (acquisition_date);

COMMIT;
