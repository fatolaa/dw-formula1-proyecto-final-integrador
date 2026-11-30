-- Capa SILVER (version 1): convertir los tipos de bronze.results directamente
CREATE SCHEMA silver;

SELECT
    CAST(resultId AS INT)         AS resultId,
    CAST(raceId AS INT)           AS raceId,
    CAST(driverId AS INT)         AS driverId,
    CAST(constructorId AS INT)    AS constructorId,
    CAST(number AS INT)           AS number,
    CAST(grid AS INT)             AS grid,
    CAST(position AS INT)         AS position,
    positionText,
    CAST(positionOrder AS INT)    AS positionOrder,
    CAST(points AS FLOAT)         AS points,
    CAST(laps AS INT)             AS laps,
    time,
    CAST(milliseconds AS INT)     AS milliseconds,
    CAST(fastestLap AS INT)       AS fastestLap,
    CAST(rank AS INT)             AS rank,
    fastestLapTime,
    CAST(fastestLapSpeed AS FLOAT) AS fastestLapSpeed,
    CAST(statusId AS INT)         AS statusId
INTO silver.results
FROM bronze.results;
