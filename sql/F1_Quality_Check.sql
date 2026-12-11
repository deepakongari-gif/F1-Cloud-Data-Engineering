-- Databricks notebook source
SELECT assert_true(
  (SELECT COUNT(*) FROM workspace.default.results)
    = (SELECT COUNT(*) FROM workspace.default.race_results)
  AND
  (SELECT COUNT(*) FROM workspace.default.race_results)
    = (SELECT COUNT(DISTINCT result_id) FROM workspace.default.race_results)
  AND
  (SELECT COUNT(*) FROM workspace.default.race_results)
    = (SELECT COUNT(*) FROM workspace.default.calculated_race_results),
  'Quality check failed: row counts differ or result IDs are duplicated'
) AS quality_check;