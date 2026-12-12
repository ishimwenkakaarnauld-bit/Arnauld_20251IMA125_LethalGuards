-- ============================================================
-- File    : 05_staging_load.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 7 - create the all-text staging table and load the raw CSV into it
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SHOW USER

-- Every staging column is plain text (VARCHAR2), so no row can be rejected during the load.
-- Column order is exactly the order of the header row of data/raw/security_incidents_raw.csv.
BEGIN EXECUTE IMMEDIATE 'DROP TABLE stg_incident_raw PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

CREATE TABLE stg_incident_raw (
  incident_id        VARCHAR2(200),
  incident_date      VARCHAR2(200),
  incident_time      VARCHAR2(200),
  alert_source       VARCHAR2(200),
  incident_type      VARCHAR2(200),
  severity           VARCHAR2(200),
  status             VARCHAR2(200),
  client_name        VARCHAR2(200),
  client_sector      VARCHAR2(200),
  site_name          VARCHAR2(200),
  site_district      VARCHAR2(200),
  lead_guard_code    VARCHAR2(200),
  lead_guard_rank    VARCHAR2(200),
  backup_guard_code  VARCHAR2(200),
  backup_guard_rank  VARCHAR2(200),
  equipment_used     VARCHAR2(200),
  police_called      VARCHAR2(200),
  response_minutes   VARCHAR2(200),
  cost_rwf           VARCHAR2(200),
  export_batch       VARCHAR2(200)
) TABLESPACE lethalguards_data;

-- ---------------------------------------------------------------------------------------
-- LOAD THE FILE WITH THE SQL DEVELOPER IMPORT DATA WIZARD (the raw file is never edited):
--   1. In the Connections panel, expand the connection > Tables > right-click STG_INCIDENT_RAW
--      > Import Data...
--   2. Select data/raw/security_incidents_raw.csv. Tick "Header" (first row is the header).
--      Encoding UTF-8, delimiter comma. Click Next.
--   3. Import Method: Insert. Choose "Existing table" columns, not "new table". Next.
--   4. Column Definition: every column should map to the column of the same name. Next, Finish.
--   5. Come back here and run the check below.
--   (Alternative: SQL*Loader or an external table, if your server allows a directory object.)
-- ---------------------------------------------------------------------------------------

-- CHECK after the import: expected 612 rows (600 incidents + 12 duplicate rows).
SELECT COUNT(*)                    AS staging_rows,
       COUNT(DISTINCT incident_id) AS distinct_incident_ids
FROM   stg_incident_raw;

SELECT * FROM stg_incident_raw WHERE ROWNUM <= 5;
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
