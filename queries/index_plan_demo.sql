-- ============================================================
-- File    : queries/index_plan_demo.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 5 - execution plan before and after adding an index
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SHOW USER
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

-- Task 5: execution plan BEFORE and AFTER adding an index. Run after the data is loaded.
-- Justification: idx_incident_incident_date speeds up date-range reports and ORDER BY incident_date.

-- Start without the index so the "before" plan is real
BEGIN EXECUTE IMMEDIATE 'DROP INDEX idx_incident_incident_date'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'INCIDENT');

PROMPT ---- BEFORE: no index on incident_date
EXPLAIN PLAN FOR
SELECT incident_id, incident_date, severity
FROM   incident
WHERE  incident_date BETWEEN DATE '2026-03-01' AND DATE '2026-03-07';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, NULL, 'BASIC +COST'));

CREATE INDEX idx_incident_incident_date ON incident (incident_date) TABLESPACE lethalguards_idx;
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'INCIDENT');

PROMPT ---- AFTER: with idx_incident_incident_date
EXPLAIN PLAN FOR
SELECT incident_id, incident_date, severity
FROM   incident
WHERE  incident_date BETWEEN DATE '2026-03-01' AND DATE '2026-03-07';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, NULL, 'BASIC +COST'));

-- On a small table the optimizer may still prefer a full scan. If so, force the comparison with a hint:
-- EXPLAIN PLAN FOR SELECT /*+ INDEX(i idx_incident_incident_date) */ incident_id FROM incident i
--   WHERE incident_date BETWEEN DATE '2026-03-01' AND DATE '2026-03-07';
