-- Capa BRONZE (version 1): tablas con tipos "correctos" desde el inicio
CREATE SCHEMA bronze;
GO

CREATE TABLE bronze.circuits (
    circuitId   INT,
    circuitRef  VARCHAR(50),
    name        VARCHAR(100),
    location    VARCHAR(100),
    country     VARCHAR(50),
    lat         VARCHAR(30),
    lng         VARCHAR(30),
    alt         VARCHAR(20),
    url         VARCHAR(200)
);

CREATE TABLE bronze.results (
    resultId        INT,
    raceId          INT,
    driverId        INT,
    constructorId   INT,
    number          INT,
    grid            INT,
    position        INT,
    positionText    VARCHAR(10),
    positionOrder   INT,
    points          FLOAT,
    laps            INT,
    time            TIME,
    milliseconds    INT,
    fastestLap      INT,
    rank            INT,
    fastestLapTime  TIME,
    fastestLapSpeed FLOAT,
    statusId        INT
);
