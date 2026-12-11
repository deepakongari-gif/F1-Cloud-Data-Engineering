FORMULA 1 CLOUD DATA CAPSTONE - SUBMISSION PACKAGE
Prepared 28 September 2026

Start with F1_Capstone_Prototype_Report.pdf. It describes implementation,
testing evidence, limitations, and demonstration order.

What is implemented:
- Azure Data Lake Gen2 raw, processed, presentation containers.
- Azure Data Factory API-to-raw pipeline with file size validation and
  failure branches; manual Debug run succeeded.
- Weekly 168-hour tumbling-window trigger configured but stopped.
- Separate Databricks Free Edition workspace with eight historical source
  tables, Silver Delta tables, four Gold tables, a four-task job, and charts.

Limitations to disclose:
- ADF does not orchestrate the separate Free Edition Databricks workspace.
- Silver and Gold managed Delta tables are in Databricks Free Edition,
  not Azure Data Lake; no Azure external Unity Catalog location was set up.
- Azure API pipeline copies current/last results JSON to one raw path.
  Historical source files were uploaded separately, not fetched by this
  API pipeline. The weekly trigger is stopped, not demonstrated running.

Files:
- sql/F1_Silver_Initial_Load.sql: initial load of eight Silver tables.
- sql/F1_Silver_Incremental_Merge.sql: four fact table MERGEs.
- sql/F1_API_Results_Merge.sql: limited 20-row 2024 API sample match/merge.
- sql/F1_Gold_Refresh.sql: Gold reporting table refresh.
- sql/F1_Quality_Check.sql: job quality check.
- adf/arm_template.zip: latest ADF export, including stopped weekly trigger.
- data/F1-prepared-raw.zip: prepared historical source data files.
- legacy/Formula1-patched.zip: original notebook exports with sample paths
  adjusted; these legacy notebooks were not the executed SQL prototype.
- evidence/: screenshots of ADLS, ADF Debug, Databricks counts, dashboard,
  four-task job Runs page, API validation, and the stopped ADF trigger.

Databricks execution order for an empty workspace:
1. Extract data/F1-prepared-raw.zip, upload its CSV/JSON files, and create
   the eight historical source tables with their correct file layouts.
2. Execute F1_Silver_Initial_Load.sql once.
3. Execute F1_Silver_Incremental_Merge.sql.
4. Load the separate 20-row 2024 round 1 API sample for API merge testing;
   execute F1_API_Results_Merge.sql after checking its staging table names.
5. Execute F1_Gold_Refresh.sql, then F1_Quality_Check.sql.
The Databricks job runs steps 3-5 in dependent task order.

The exact existing Databricks workspace is not exported by this submission
ZIP. Screenshots and report show test outputs. No passwords, access keys,
or tokens are included.

Cost control: keep the ADF trigger stopped. After assessment and backup,
delete the Azure resource group to stop associated resource usage.
