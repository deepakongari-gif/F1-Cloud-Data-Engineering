-- Databricks notebook source
-- Applies the 20-row Jolpica 2024 Bahrain API sample to existing Silver results.
-- The sample is matched to archive IDs through driver_ref and race_id.
-- It updates only fields supplied by the API sample and does not invent new result IDs.

MERGE INTO workspace.silver.results AS t
USING (
  SELECT TRY_CAST(r.resultId AS INT) AS result_id,
         TRY_CAST(a.grid AS INT) AS grid,
         TRY_CAST(a.position AS INT) AS position,
         TRY_CAST(a.points AS DOUBLE) AS points,
         TRY_CAST(a.laps AS INT) AS laps
  FROM workspace.default.api_results_bronze AS a
  JOIN workspace.default.drivers AS d
    ON a.driver_ref = d.driverRef
  JOIN workspace.default.constructors AS c
    ON a.constructor_ref = c.constructorRef
  JOIN workspace.default.results AS r
    ON TRY_CAST(a.race_id AS INT) = TRY_CAST(r.raceId AS INT)
   AND d.driverId = r.driverId
   AND c.constructorId = r.constructorId
  WHERE TRY_CAST(a.race_id AS INT) = 1121
) AS s
ON t.result_id = s.result_id
WHEN MATCHED AND NOT (
  t.grid <=> s.grid AND t.position <=> s.position AND
  t.points <=> s.points AND t.laps <=> s.laps
) THEN UPDATE SET
  t.grid = s.grid,
  t.position = s.position,
  t.points = s.points,
  t.laps = s.laps,
  t.update_date = current_timestamp();

-- COMMAND ----------

SELECT COUNT(*) AS api_rows,
       COUNT(t.result_id) AS matched_silver_rows,
       SUM(CASE WHEN t.points <=> TRY_CAST(a.points AS DOUBLE) THEN 0 ELSE 1 END) AS points_differences
FROM workspace.default.api_results_bronze a
JOIN workspace.default.drivers d ON a.driver_ref = d.driverRef
LEFT JOIN workspace.silver.results t
  ON TRY_CAST(a.race_id AS INT) = t.race_id AND TRY_CAST(d.driverId AS INT) = t.driver_id
WHERE TRY_CAST(a.race_id AS INT) = 1121;
