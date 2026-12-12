-- ============================================================
-- File    : 06_clean.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 8 - clean the staged data step by step and record how many rows each step changed
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
SHOW USER

-- The raw staging table is never changed. Cleaning happens on copies.
BEGIN EXECUTE IMMEDIATE 'DROP TABLE clean_log PURGE';          EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE stg_incident_clean PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE stg_incident_typed PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE stg_incident_reject PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

CREATE TABLE clean_log (
  step_no       NUMBER(3),
  step_name     VARCHAR2(200),
  rows_changed  NUMBER(10),
  logged_at     DATE DEFAULT SYSDATE
) TABLESPACE lethalguards_data;

CREATE TABLE stg_incident_clean TABLESPACE lethalguards_data AS
SELECT * FROM stg_incident_raw;

INSERT INTO clean_log (step_no, step_name, rows_changed)
SELECT 0, 'Rows copied from stg_incident_raw (starting point)', COUNT(*) FROM stg_incident_clean;
COMMIT;

-- STEP 1: trim leading and trailing spaces in every text column
DECLARE v_n NUMBER;
BEGIN
  UPDATE stg_incident_clean SET
      incident_id = TRIM(incident_id),
      incident_date = TRIM(incident_date),
      incident_time = TRIM(incident_time),
      alert_source = TRIM(alert_source),
      incident_type = TRIM(incident_type),
      severity = TRIM(severity),
      status = TRIM(status),
      client_name = TRIM(client_name),
      client_sector = TRIM(client_sector),
      site_name = TRIM(site_name),
      site_district = TRIM(site_district),
      lead_guard_code = TRIM(lead_guard_code),
      lead_guard_rank = TRIM(lead_guard_rank),
      backup_guard_code = TRIM(backup_guard_code),
      backup_guard_rank = TRIM(backup_guard_rank),
      equipment_used = TRIM(equipment_used),
      police_called = TRIM(police_called),
      response_minutes = TRIM(response_minutes),
      cost_rwf = TRIM(cost_rwf),
      export_batch = TRIM(export_batch)
  WHERE incident_id <> TRIM(incident_id)
      OR incident_date <> TRIM(incident_date)
      OR incident_time <> TRIM(incident_time)
      OR alert_source <> TRIM(alert_source)
      OR incident_type <> TRIM(incident_type)
      OR severity <> TRIM(severity)
      OR status <> TRIM(status)
      OR client_name <> TRIM(client_name)
      OR client_sector <> TRIM(client_sector)
      OR site_name <> TRIM(site_name)
      OR site_district <> TRIM(site_district)
      OR lead_guard_code <> TRIM(lead_guard_code)
      OR lead_guard_rank <> TRIM(lead_guard_rank)
      OR backup_guard_code <> TRIM(backup_guard_code)
      OR backup_guard_rank <> TRIM(backup_guard_rank)
      OR equipment_used <> TRIM(equipment_used)
      OR police_called <> TRIM(police_called)
      OR response_minutes <> TRIM(response_minutes)
      OR cost_rwf <> TRIM(cost_rwf)
      OR export_batch <> TRIM(export_batch);
  v_n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed) VALUES (1, 'Trim spaces in text columns (rows changed)', v_n);
  COMMIT;
END;
/

-- STEP 2: remove exact duplicate rows (keep one copy of each)
DECLARE v_n NUMBER;
BEGIN
  DELETE FROM stg_incident_clean
  WHERE  ROWID IN (SELECT rid
                   FROM  (SELECT ROWID AS rid,
                                 ROW_NUMBER() OVER (PARTITION BY incident_id, incident_date, incident_time, alert_source, incident_type, severity, status, client_name, client_sector, site_name, site_district, lead_guard_code, lead_guard_rank, backup_guard_code, backup_guard_rank, equipment_used, police_called, response_minutes, cost_rwf, export_batch
                                                    ORDER BY ROWID) AS rn
                          FROM   stg_incident_clean)
                   WHERE rn > 1);
  v_n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed) VALUES (2, 'Remove exact duplicate rows (rows deleted)', v_n);
  COMMIT;
END;
/

-- STEP 3: merge district spelling variants (case, trailing "District") into one spelling
DECLARE v_n NUMBER;
BEGIN
  UPDATE stg_incident_clean
  SET    site_district = INITCAP(TRIM(REGEXP_REPLACE(site_district, '[[:space:]]*district[[:space:]]*$', '', 1, 1, 'i')))
  WHERE  site_district IS NOT NULL
  AND    site_district <> INITCAP(TRIM(REGEXP_REPLACE(site_district, '[[:space:]]*district[[:space:]]*$', '', 1, 1, 'i')));
  v_n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed) VALUES (3, 'Merge district spelling variants (rows changed)', v_n);
  COMMIT;
END;
/

-- STEP 4: standardise police_called to Y / N
DECLARE v_n NUMBER;
BEGIN
  UPDATE stg_incident_clean
  SET    police_called = CASE UPPER(police_called) WHEN 'YES' THEN 'Y' WHEN 'NO' THEN 'N' END
  WHERE  UPPER(police_called) IN ('YES', 'NO');
  v_n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed) VALUES (4, 'Standardise police_called Yes/No to Y/N (rows changed)', v_n);
  COMMIT;
END;
/

-- STEP 5: convert types (text to DATE and NUMBER) into a typed table.
-- The counts are taken first from the text table so each conversion is recorded.
DECLARE v_n NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_n FROM stg_incident_clean
  WHERE  REGEXP_LIKE(incident_date, '^[0-9]{2}/[0-9]{2}/[0-9]{4}$');
  INSERT INTO clean_log (step_no, step_name, rows_changed) VALUES (5, 'Dates written DD/MM/YYYY converted to DATE (rows)', v_n);

  SELECT COUNT(*) INTO v_n FROM stg_incident_clean
  WHERE  incident_date IS NOT NULL
  AND    NOT REGEXP_LIKE(incident_date, '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')
  AND    NOT REGEXP_LIKE(incident_date, '^[0-9]{2}/[0-9]{2}/[0-9]{4}$');
  INSERT INTO clean_log (step_no, step_name, rows_changed) VALUES (6, 'Unreadable dates set to NULL (rows)', v_n);

  SELECT COUNT(*) INTO v_n FROM stg_incident_clean WHERE cost_rwf IS NOT NULL;
  INSERT INTO clean_log (step_no, step_name, rows_changed) VALUES (7, 'cost_rwf text such as "36,000 RWF" converted to NUMBER (rows)', v_n);

  SELECT COUNT(*) INTO v_n FROM stg_incident_clean
  WHERE  response_minutes IS NOT NULL
  AND    (NOT REGEXP_LIKE(response_minutes, '^[0-9]+$') OR TO_NUMBER(CASE WHEN REGEXP_LIKE(response_minutes, '^[0-9]+$') THEN response_minutes END) <= 0);
  INSERT INTO clean_log (step_no, step_name, rows_changed) VALUES (8, 'Impossible response_minutes (0 or negative) set to NULL (rows)', v_n);
  COMMIT;
END;
/

CREATE TABLE stg_incident_typed TABLESPACE lethalguards_data AS
SELECT incident_id,
       CASE WHEN REGEXP_LIKE(incident_date, '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') THEN TO_DATE(incident_date, 'YYYY-MM-DD')
            WHEN REGEXP_LIKE(incident_date, '^[0-9]{2}/[0-9]{2}/[0-9]{4}$') THEN TO_DATE(incident_date, 'DD/MM/YYYY')
       END                                                            AS incident_date,
       incident_time, alert_source, incident_type, severity, status,
       client_name, client_sector, site_name, site_district,
       lead_guard_code, lead_guard_rank, backup_guard_code, backup_guard_rank,
       equipment_used, police_called,
       CASE WHEN REGEXP_LIKE(response_minutes, '^[0-9]+$') AND TO_NUMBER(response_minutes) > 0
            THEN TO_NUMBER(response_minutes) END                      AS response_minutes,
       TO_NUMBER(REGEXP_REPLACE(cost_rwf, '[^0-9]', ''))              AS cost_rwf
FROM   stg_incident_clean;

-- STEP 6: set aside rows that miss a required value (they cannot satisfy NOT NULL constraints).
-- They are kept in stg_incident_reject with the reason, not silently lost.
CREATE TABLE stg_incident_reject TABLESPACE lethalguards_data AS
SELECT t.*,
       CASE WHEN incident_date IS NULL AND severity IS NULL THEN 'missing incident_date and severity'
            WHEN incident_date IS NULL THEN 'missing incident_date'
            WHEN severity      IS NULL THEN 'missing severity'
            ELSE 'missing another required value' END AS reject_reason
FROM   stg_incident_typed t
WHERE  incident_date IS NULL OR incident_time IS NULL OR incident_type IS NULL OR severity IS NULL
   OR  status IS NULL OR client_name IS NULL OR client_sector IS NULL OR site_name IS NULL
   OR  site_district IS NULL OR lead_guard_code IS NULL OR lead_guard_rank IS NULL;

DECLARE v_n NUMBER;
BEGIN
  DELETE FROM stg_incident_typed WHERE incident_id IN (SELECT incident_id FROM stg_incident_reject);
  v_n := SQL%ROWCOUNT;
  INSERT INTO clean_log (step_no, step_name, rows_changed) VALUES (9, 'Rows set aside in stg_incident_reject (missing required value)', v_n);
  INSERT INTO clean_log (step_no, step_name, rows_changed)
  SELECT 10, 'Rows ready to load (stg_incident_typed)', COUNT(*) FROM stg_incident_typed;
  COMMIT;
END;
/

-- Result: how many rows each cleaning step changed
SELECT step_no, step_name, rows_changed FROM clean_log ORDER BY step_no;
SELECT reject_reason, COUNT(*) AS rows_rejected FROM stg_incident_reject GROUP BY reject_reason;
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
