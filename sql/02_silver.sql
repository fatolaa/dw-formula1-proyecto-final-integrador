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
