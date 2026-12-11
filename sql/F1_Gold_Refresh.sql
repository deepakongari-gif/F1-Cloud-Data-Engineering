-- Databricks notebook source
-- DBTITLE 0,race_results
CREATE OR REPLACE TABLE workspace.default.race_results AS
SELECT
  TRY_CAST(re.resultId AS INT) AS result_id,
  TRY_CAST(re.raceId AS INT) AS race_id,
  TRY_CAST(ra.year AS INT) AS race_year,
  ra.name AS race_name,
  ra.date AS race_date,
  CONCAT(d.forename, ' ', d.surname) AS driver_name,
  c.name AS constructor_name,
  TRY_CAST(re.grid AS INT) AS grid,
  TRY_CAST(re.position AS INT) AS position,
  TRY_CAST(re.points AS DOUBLE) AS points
FROM workspace.default.results re
JOIN workspace.default.races ra ON re.raceId = ra.raceId
JOIN workspace.default.drivers d ON re.driverId = d.driverId
JOIN workspace.default.constructors c ON re.constructorId = c.constructorId;

-- COMMAND ----------

-- DBTITLE 1,driver_standings
CREATE OR REPLACE TABLE workspace.default.driver_standings AS
SELECT
  race_year,
  driver_name,
  SUM(points) AS total_points,
  SUM(CASE WHEN position = 1 THEN 1 ELSE 0 END) AS wins
FROM workspace.default.race_results
GROUP BY race_year, driver_name;

-- COMMAND ----------

-- DBTITLE 1,constructor_standings
CREATE OR REPLACE TABLE workspace.default.constructor_standings AS
SELECT
  race_year,
  constructor_name,
  SUM(points) AS total_points,
  SUM(CASE WHEN position = 1 THEN 1 ELSE 0 END) AS wins
FROM workspace.default.race_results
GROUP BY race_year, constructor_name;

-- COMMAND ----------

-- DBTITLE 1,calculated_race_results
CREATE OR REPLACE TABLE workspace.default.calculated_race_results AS
SELECT
  result_id,
  race_id,
  race_year,
  race_name,
  race_date,
  driver_name,
  constructor_name,
  grid,
  position,
  points,
  CASE
    WHEN position BETWEEN 1 AND 10
    THEN element_at(array(25, 18, 15, 12, 10, 8, 6, 4, 2, 1), position)
    ELSE 0
  END AS calculated_points
FROM workspace.default.race_results;