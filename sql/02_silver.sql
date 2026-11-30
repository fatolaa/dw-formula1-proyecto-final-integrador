-- Capa SILVER (version 2): los \N de bronze se convierten a NULL antes del CAST
-- (el esquema silver ya fue creado antes)

DROP TABLE IF EXISTS silver.results;

SELECT
    CAST(NULLIF(resultId, '\N') AS INT)         AS resultId,
    CAST(NULLIF(raceId, '\N') AS INT)           AS raceId,
    CAST(NULLIF(driverId, '\N') AS INT)         AS driverId,
    CAST(NULLIF(constructorId, '\N') AS INT)    AS constructorId,
    CAST(NULLIF(number, '\N') AS INT)           AS number,
    CAST(NULLIF(grid, '\N') AS INT)             AS grid,
    CAST(NULLIF(position, '\N') AS INT)         AS position,
    positionText,
    CAST(NULLIF(positionOrder, '\N') AS INT)    AS positionOrder,
    CAST(NULLIF(points, '\N') AS FLOAT)         AS points,
    CAST(NULLIF(laps, '\N') AS INT)             AS laps,
    NULLIF(time, '\N')                          AS time,
    CAST(NULLIF(milliseconds, '\N') AS INT)     AS milliseconds,
    CAST(NULLIF(fastestLap, '\N') AS INT)       AS fastestLap,
    CAST(NULLIF(rank, '\N') AS INT)             AS rank,
    NULLIF(fastestLapTime, '\N')                AS fastestLapTime,
    CAST(NULLIF(fastestLapSpeed, '\N') AS FLOAT) AS fastestLapSpeed,
    CAST(NULLIF(statusId, '\N') AS INT)         AS statusId
INTO silver.results
FROM bronze.results;

-- ---------- circuits ----------
-- v1 fallaba: 'N/A' en alt no se puede convertir a INT. Se usa TRY_CAST.
DROP TABLE IF EXISTS silver.circuits;

SELECT
    CAST(circuitId AS INT)        AS circuitId,
    circuitRef,
    name,
    location,
    country,
    TRY_CAST(lat AS FLOAT)        AS lat,
    TRY_CAST(lng AS FLOAT)        AS lng,
    TRY_CAST(alt AS INT)          AS alt,
    url
INTO silver.circuits
FROM bronze.circuits;

-- ---------- drivers ----------
-- v1 fallaba: '\N' en number. Se usa TRY_CAST y NULLIF.
DROP TABLE IF EXISTS silver.drivers;

SELECT
    CAST(driverId AS INT)               AS driverId,
    driverRef,
    TRY_CAST(NULLIF(number, '\N') AS INT) AS number,
    NULLIF(code, '\N')                  AS code,
    forename,
    surname,
    TRY_CAST(NULLIF(dob, '\N') AS DATE) AS dob,
    nationality,
    url
INTO silver.drivers
FROM bronze.drivers;

-- ---------- constructors ----------
DROP TABLE IF EXISTS silver.constructors;

SELECT
    CAST(constructorId AS INT) AS constructorId,
    constructorRef,
    name,
    nationality,
    url
INTO silver.constructors
FROM bronze.constructors;

-- ---------- status ----------
DROP TABLE IF EXISTS silver.status;

SELECT
    CAST(statusId AS INT) AS statusId,
    status
INTO silver.status
FROM bronze.status;

-- ---------- races ----------
DROP TABLE IF EXISTS silver.races;

SELECT
    CAST(raceId AS INT)                        AS raceId,
    CAST(year AS INT)                          AS year,
    CAST(round AS INT)                         AS round,
    CAST(circuitId AS INT)                     AS circuitId,
    name,
    TRY_CAST(NULLIF(date, '\N') AS DATE)       AS date,
    TRY_CAST(NULLIF(time, '\N') AS TIME)       AS time,
    url
INTO silver.races
FROM bronze.races;

-- ---------- pit_stops ----------
DROP TABLE IF EXISTS silver.pit_stops;

SELECT
    CAST(raceId AS INT)                              AS raceId,
    CAST(driverId AS INT)                            AS driverId,
    CAST(stop AS INT)                                AS stop,
    CAST(lap AS INT)                                 AS lap,
    TRY_CAST(NULLIF(time, '\N') AS TIME)             AS time,
    TRY_CAST(NULLIF(duration, '\N') AS FLOAT)        AS duration_seg,
    TRY_CAST(NULLIF(milliseconds, '\N') AS INT)      AS milliseconds
INTO silver.pit_stops
FROM bronze.pit_stops;

-- ---------- drivers v2: deduplicar ----------
-- ADF fallo en gold: "Violation of UNIQUE KEY ... duplicate key value is (286)".
-- bronze.drivers (874 filas) tenia 13 driverId repetidos; se conserva una fila por driverId (861).
DROP TABLE IF EXISTS silver.drivers;

WITH d AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY driverId ORDER BY (SELECT 0)) AS rn
    FROM bronze.drivers
)
SELECT
    CAST(driverId AS INT)                 AS driverId,
    driverRef,
    TRY_CAST(NULLIF(number, '\N') AS INT) AS number,
    NULLIF(code, '\N')                    AS code,
    forename,
    surname,
    TRY_CAST(NULLIF(dob, '\N') AS DATE)   AS dob,
    nationality,
    url
INTO silver.drivers
FROM d
WHERE rn = 1;

-- ---------- results v2: cuarentena y deduplicar ----------
-- bronze.results (27562 filas) tiene 803 resultId repetidos. Las repetidas van a silver.quarantine_results
-- y silver.results conserva una fila por resultId (26759).
INSERT INTO silver.quarantine_results (raw_result_id, raw_race_id, raw_driver_id, raw_constructor_id, raw_points, quarantine_reason, _source_file)
SELECT resultId, raceId, driverId, constructorId, points, 'resultId duplicado', 'results.csv'
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY resultId ORDER BY (SELECT 0)) AS rn FROM bronze.results) x
WHERE rn > 1;

DROP TABLE IF EXISTS silver.results;

WITH r AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY resultId ORDER BY (SELECT 0)) AS rn
    FROM bronze.results
)
SELECT
    CAST(NULLIF(resultId, '\N') AS INT)          AS resultId,
    CAST(NULLIF(raceId, '\N') AS INT)            AS raceId,
    CAST(NULLIF(driverId, '\N') AS INT)          AS driverId,
    CAST(NULLIF(constructorId, '\N') AS INT)     AS constructorId,
    TRY_CAST(NULLIF(number, '\N') AS INT)        AS number,
    CAST(NULLIF(grid, '\N') AS INT)              AS grid,
    TRY_CAST(NULLIF(position, '\N') AS INT)      AS position,
    positionText,
    CAST(NULLIF(positionOrder, '\N') AS INT)     AS positionOrder,
    CAST(NULLIF(points, '\N') AS FLOAT)          AS points,
    CAST(NULLIF(laps, '\N') AS INT)              AS laps,
    NULLIF(time, '\N')                           AS time,
    TRY_CAST(NULLIF(milliseconds, '\N') AS INT)  AS milliseconds,
    TRY_CAST(NULLIF(fastestLap, '\N') AS INT)    AS fastestLap,
    TRY_CAST(NULLIF(rank, '\N') AS INT)          AS rank,
    NULLIF(fastestLapTime, '\N')                 AS fastestLapTime,
    TRY_CAST(NULLIF(fastestLapSpeed, '\N') AS FLOAT) AS fastestLapSpeed,
    CAST(NULLIF(statusId, '\N') AS INT)          AS statusId
INTO silver.results
FROM r
WHERE rn = 1;

-- ---------- results v3: puntos negativos a cuarentena ----------
-- ADF fallo en gold: CHECK constraint CK__fact_race__point__ (points >= 0).
-- silver.results tenia 10 filas con points < 0 (minimo -25). Se mueven a quarantine_results.
INSERT INTO silver.quarantine_results (raw_result_id, raw_race_id, raw_driver_id, raw_constructor_id, raw_points, quarantine_reason, _source_file)
SELECT resultId, raceId, driverId, constructorId, points, 'puntos negativos', 'results.csv'
FROM silver.results
WHERE points < 0;

DELETE FROM silver.results WHERE points < 0;

-- ---------- pit_stops v2: deduplicar ----------
-- Antes de correr pl_gold_hechos se detectaron 171 grupos (raceId, driverId, stop) repetidos,
-- que romperian UNIQUE (race_sk, driver_sk, stop_number) en gold.fact_pit_stops.
DROP TABLE IF EXISTS silver.pit_stops;

WITH p AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY raceId, driverId, stop ORDER BY (SELECT 0)) AS rn
    FROM bronze.pit_stops
)
SELECT
    CAST(raceId AS INT)                              AS raceId,
    CAST(driverId AS INT)                            AS driverId,
    CAST(stop AS INT)                                AS stop,
    CAST(lap AS INT)                                 AS lap,
    TRY_CAST(NULLIF(time, '\N') AS TIME)             AS time,
    TRY_CAST(NULLIF(duration, '\N') AS FLOAT)        AS duration_seg,
    TRY_CAST(NULLIF(milliseconds, '\N') AS INT)      AS milliseconds
INTO silver.pit_stops
FROM p
WHERE rn = 1;
