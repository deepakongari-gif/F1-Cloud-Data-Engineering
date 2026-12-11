-- Databricks notebook source
-- Run after the initial Silver load. This merges newly uploaded source rows into four Delta fact tables.
-- Unchanged rows retain their original create_date and update_date.

MERGE INTO workspace.silver.results AS t
USING (
  SELECT TRY_CAST(resultId AS INT) AS result_id, TRY_CAST(raceId AS INT) AS race_id,
         TRY_CAST(driverId AS INT) AS driver_id, TRY_CAST(constructorId AS INT) AS constructor_id,
         TRY_CAST(grid AS INT) AS grid, TRY_CAST(position AS INT) AS position,
         TRY_CAST(points AS DOUBLE) AS points, TRY_CAST(laps AS INT) AS laps,
         TRY_CAST(milliseconds AS BIGINT) AS milliseconds,
         TRY_CAST(fastestLap AS INT) AS fastest_lap
  FROM workspace.default.results
) AS s
ON t.result_id = s.result_id
WHEN MATCHED AND NOT (
  t.race_id <=> s.race_id AND t.driver_id <=> s.driver_id AND
  t.constructor_id <=> s.constructor_id AND t.grid <=> s.grid AND
  t.position <=> s.position AND t.points <=> s.points AND
  t.laps <=> s.laps AND t.milliseconds <=> s.milliseconds AND
  t.fastest_lap <=> s.fastest_lap
) THEN UPDATE SET
  t.race_id = s.race_id, t.driver_id = s.driver_id,
  t.constructor_id = s.constructor_id, t.grid = s.grid,
  t.position = s.position, t.points = s.points, t.laps = s.laps,
  t.milliseconds = s.milliseconds, t.fastest_lap = s.fastest_lap,
  t.update_date = current_timestamp()
WHEN NOT MATCHED THEN INSERT (
  result_id, race_id, driver_id, constructor_id, grid, position, points,
  laps, milliseconds, fastest_lap, create_date, update_date
) VALUES (
  s.result_id, s.race_id, s.driver_id, s.constructor_id, s.grid, s.position,
  s.points, s.laps, s.milliseconds, s.fastest_lap,
  current_timestamp(), current_timestamp()
);

-- COMMAND ----------

MERGE INTO workspace.silver.pit_stops AS t
USING (
  SELECT TRY_CAST(raceId AS INT) AS race_id, TRY_CAST(driverId AS INT) AS driver_id,
         TRY_CAST(stop AS INT) AS stop_number, TRY_CAST(lap AS INT) AS lap,
         time AS stop_time, duration, TRY_CAST(milliseconds AS BIGINT) AS milliseconds
  FROM workspace.default.pit_stops
) AS s
ON t.race_id = s.race_id AND t.driver_id = s.driver_id AND t.stop_number = s.stop_number
WHEN MATCHED AND NOT (
  t.lap <=> s.lap AND t.stop_time <=> s.stop_time AND
  t.duration <=> s.duration AND t.milliseconds <=> s.milliseconds
) THEN UPDATE SET
  t.lap = s.lap, t.stop_time = s.stop_time, t.duration = s.duration,
  t.milliseconds = s.milliseconds, t.update_date = current_timestamp()
WHEN NOT MATCHED THEN INSERT (
  race_id, driver_id, stop_number, lap, stop_time, duration,
  milliseconds, create_date, update_date
) VALUES (
  s.race_id, s.driver_id, s.stop_number, s.lap, s.stop_time, s.duration,
  s.milliseconds, current_timestamp(), current_timestamp()
);

-- COMMAND ----------

MERGE INTO workspace.silver.lap_times AS t
USING (
  SELECT TRY_CAST(raceId AS INT) AS race_id, TRY_CAST(driverId AS INT) AS driver_id,
         TRY_CAST(lap AS INT) AS lap, TRY_CAST(position AS INT) AS position,
         time AS lap_time, TRY_CAST(milliseconds AS BIGINT) AS milliseconds
  FROM workspace.default.lap_times
) AS s
ON t.race_id = s.race_id AND t.driver_id = s.driver_id AND t.lap = s.lap
WHEN MATCHED AND NOT (
  t.position <=> s.position AND t.lap_time <=> s.lap_time AND
  t.milliseconds <=> s.milliseconds
) THEN UPDATE SET
  t.position = s.position, t.lap_time = s.lap_time,
  t.milliseconds = s.milliseconds, t.update_date = current_timestamp()
WHEN NOT MATCHED THEN INSERT (
  race_id, driver_id, lap, position, lap_time, milliseconds,
  create_date, update_date
) VALUES (
  s.race_id, s.driver_id, s.lap, s.position, s.lap_time, s.milliseconds,
  current_timestamp(), current_timestamp()
);

-- COMMAND ----------

MERGE INTO workspace.silver.qualifying AS t
USING (
  SELECT TRY_CAST(qualifyId AS INT) AS qualify_id, TRY_CAST(raceId AS INT) AS race_id,
         TRY_CAST(driverId AS INT) AS driver_id,
         TRY_CAST(constructorId AS INT) AS constructor_id,
         TRY_CAST(number AS INT) AS car_number,
         TRY_CAST(position AS INT) AS position, q1, q2, q3
  FROM workspace.default.qualifying
) AS s
ON t.qualify_id = s.qualify_id
WHEN MATCHED AND NOT (
  t.race_id <=> s.race_id AND t.driver_id <=> s.driver_id AND
  t.constructor_id <=> s.constructor_id AND t.car_number <=> s.car_number AND
  t.position <=> s.position AND t.q1 <=> s.q1 AND t.q2 <=> s.q2 AND t.q3 <=> s.q3
) THEN UPDATE SET
  t.race_id = s.race_id, t.driver_id = s.driver_id,
  t.constructor_id = s.constructor_id, t.car_number = s.car_number,
  t.position = s.position, t.q1 = s.q1, t.q2 = s.q2, t.q3 = s.q3,
  t.update_date = current_timestamp()
WHEN NOT MATCHED THEN INSERT (
  qualify_id, race_id, driver_id, constructor_id, car_number,
  position, q1, q2, q3, create_date, update_date
) VALUES (
  s.qualify_id, s.race_id, s.driver_id, s.constructor_id, s.car_number,
  s.position, s.q1, s.q2, s.q3, current_timestamp(), current_timestamp()
);

-- COMMAND ----------

SELECT 'results' AS entity, COUNT(*) AS row_count, COUNT(DISTINCT result_id) AS unique_keys,
       MAX(update_date) AS latest_update FROM workspace.silver.results
UNION ALL SELECT 'pit_stops', COUNT(*), COUNT(DISTINCT named_struct('race',race_id,'driver',driver_id,'stop',stop_number)), MAX(update_date)
FROM workspace.silver.pit_stops
UNION ALL SELECT 'lap_times', COUNT(*), COUNT(DISTINCT named_struct('race',race_id,'driver',driver_id,'lap',lap)), MAX(update_date)
FROM workspace.silver.lap_times
UNION ALL SELECT 'qualifying', COUNT(*), COUNT(DISTINCT qualify_id), MAX(update_date)
FROM workspace.silver.qualifying;
