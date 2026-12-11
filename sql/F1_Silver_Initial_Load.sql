-- Databricks notebook source
-- First execution: build managed Delta Silver tables from the eight uploaded source tables.
-- Do not run this notebook again after incremental MERGE is configured: CREATE OR REPLACE resets audit dates.
CREATE SCHEMA IF NOT EXISTS workspace.silver;

-- COMMAND ----------

CREATE OR REPLACE TABLE workspace.silver.circuits USING DELTA AS
SELECT TRY_CAST(circuitId AS INT) AS circuit_id, circuitRef AS circuit_ref,
       name, location, country, TRY_CAST(lat AS DOUBLE) AS latitude,
       TRY_CAST(lng AS DOUBLE) AS longitude
FROM workspace.default.circuits;

-- COMMAND ----------

CREATE OR REPLACE TABLE workspace.silver.races USING DELTA AS
SELECT TRY_CAST(raceId AS INT) AS race_id, TRY_CAST(year AS INT) AS race_year,
       TRY_CAST(round AS INT) AS race_round, TRY_CAST(circuitId AS INT) AS circuit_id,
       name, TRY_CAST(date AS DATE) AS race_date, time AS race_time
FROM workspace.default.races;

-- COMMAND ----------

CREATE OR REPLACE TABLE workspace.silver.constructors USING DELTA AS
SELECT TRY_CAST(constructorId AS INT) AS constructor_id, constructorRef AS constructor_ref,
       name, nationality
FROM workspace.default.constructors;

-- COMMAND ----------

CREATE OR REPLACE TABLE workspace.silver.drivers USING DELTA AS
SELECT TRY_CAST(driverId AS INT) AS driver_id, driverRef AS driver_ref,
       TRY_CAST(number AS INT) AS driver_number, code, forename, surname,
       TRY_CAST(dob AS DATE) AS date_of_birth, nationality
FROM workspace.default.drivers;

-- COMMAND ----------

CREATE OR REPLACE TABLE workspace.silver.results USING DELTA AS
SELECT TRY_CAST(resultId AS INT) AS result_id, TRY_CAST(raceId AS INT) AS race_id,
       TRY_CAST(driverId AS INT) AS driver_id, TRY_CAST(constructorId AS INT) AS constructor_id,
       TRY_CAST(grid AS INT) AS grid, TRY_CAST(position AS INT) AS position,
       TRY_CAST(points AS DOUBLE) AS points, TRY_CAST(laps AS INT) AS laps,
       TRY_CAST(milliseconds AS BIGINT) AS milliseconds,
       TRY_CAST(fastestLap AS INT) AS fastest_lap,
       current_timestamp() AS create_date, current_timestamp() AS update_date
FROM workspace.default.results;

-- COMMAND ----------

CREATE OR REPLACE TABLE workspace.silver.pit_stops USING DELTA AS
SELECT TRY_CAST(raceId AS INT) AS race_id, TRY_CAST(driverId AS INT) AS driver_id,
       TRY_CAST(stop AS INT) AS stop_number, TRY_CAST(lap AS INT) AS lap,
       time AS stop_time, duration, TRY_CAST(milliseconds AS BIGINT) AS milliseconds,
       current_timestamp() AS create_date, current_timestamp() AS update_date
FROM workspace.default.pit_stops;

-- COMMAND ----------

CREATE OR REPLACE TABLE workspace.silver.lap_times USING DELTA AS
SELECT TRY_CAST(raceId AS INT) AS race_id, TRY_CAST(driverId AS INT) AS driver_id,
       TRY_CAST(lap AS INT) AS lap, TRY_CAST(position AS INT) AS position,
       time AS lap_time, TRY_CAST(milliseconds AS BIGINT) AS milliseconds,
       current_timestamp() AS create_date, current_timestamp() AS update_date
FROM workspace.default.lap_times;

-- COMMAND ----------

CREATE OR REPLACE TABLE workspace.silver.qualifying USING DELTA AS
SELECT TRY_CAST(qualifyId AS INT) AS qualify_id, TRY_CAST(raceId AS INT) AS race_id,
       TRY_CAST(driverId AS INT) AS driver_id,
       TRY_CAST(constructorId AS INT) AS constructor_id,
       TRY_CAST(number AS INT) AS car_number, TRY_CAST(position AS INT) AS position,
       q1, q2, q3,
       current_timestamp() AS create_date, current_timestamp() AS update_date
FROM workspace.default.qualifying;

-- COMMAND ----------

SELECT 'circuits' AS entity, COUNT(*) AS rows_loaded FROM workspace.silver.circuits
UNION ALL SELECT 'races', COUNT(*) FROM workspace.silver.races
UNION ALL SELECT 'constructors', COUNT(*) FROM workspace.silver.constructors
UNION ALL SELECT 'drivers', COUNT(*) FROM workspace.silver.drivers
UNION ALL SELECT 'results', COUNT(*) FROM workspace.silver.results
UNION ALL SELECT 'pit_stops', COUNT(*) FROM workspace.silver.pit_stops
UNION ALL SELECT 'lap_times', COUNT(*) FROM workspace.silver.lap_times
UNION ALL SELECT 'qualifying', COUNT(*) FROM workspace.silver.qualifying;
