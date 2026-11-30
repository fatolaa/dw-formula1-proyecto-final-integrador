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
    resultId        VARCHAR(20),
    raceId          VARCHAR(20),
    driverId        VARCHAR(20),
    constructorId   VARCHAR(20),
    number          VARCHAR(20),
    grid            VARCHAR(20),
    position        VARCHAR(20),
    positionText    VARCHAR(10),
    positionOrder   VARCHAR(20),
    points          VARCHAR(20),
    laps            VARCHAR(20),
    time            VARCHAR(30),
    milliseconds    VARCHAR(20),
    fastestLap      VARCHAR(20),
    rank            VARCHAR(20),
    fastestLapTime  VARCHAR(30),
    fastestLapSpeed VARCHAR(30),
    statusId        VARCHAR(20)
);
