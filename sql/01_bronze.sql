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

CREATE TABLE bronze.constructors (
    constructorId  VARCHAR(20),
    constructorRef VARCHAR(50),
    name           VARCHAR(100),
    nationality    VARCHAR(50),
    url            VARCHAR(200)
);

CREATE TABLE bronze.drivers (
    driverId    VARCHAR(20),
    driverRef   VARCHAR(50),
    number      VARCHAR(20),
    code        VARCHAR(10),
    forename    VARCHAR(50),
    surname     VARCHAR(50),
    dob         VARCHAR(20),
    nationality VARCHAR(50),
    url         VARCHAR(200)
);

CREATE TABLE bronze.status (
    statusId VARCHAR(20),
    status   VARCHAR(100)
);

CREATE TABLE bronze.races (
    raceId      VARCHAR(20),
    year        VARCHAR(10),
    round       VARCHAR(10),
    circuitId   VARCHAR(20),
    name        VARCHAR(100),
    date        VARCHAR(20),
    time        VARCHAR(20),
    url         VARCHAR(200),
    fp1_date    VARCHAR(20),
    fp1_time    VARCHAR(20),
    fp2_date    VARCHAR(20),
    fp2_time    VARCHAR(20),
    fp3_date    VARCHAR(20),
    fp3_time    VARCHAR(20),
    quali_date  VARCHAR(20),
    quali_time  VARCHAR(20),
    sprint_date VARCHAR(20),
    sprint_time VARCHAR(20)
);

CREATE TABLE bronze.pit_stops (
    raceId       VARCHAR(20),
    driverId     VARCHAR(20),
    stop         VARCHAR(10),
    lap          VARCHAR(10),
    time         VARCHAR(20),
    duration     VARCHAR(20),
    milliseconds VARCHAR(20)
);
