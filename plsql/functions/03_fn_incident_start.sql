-- ============================================================
-- File    : plsql/functions/03_fn_incident_start.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Function - combine INCIDENT_DATE and INCIDENT_TIME (text HH24:MI) into one DATE
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

CREATE OR REPLACE FUNCTION fn_incident_start (
  p_incident_id IN incident.incident_id%TYPE
) RETURN DATE
IS
  v_date incident.incident_date%TYPE;
  v_time incident.incident_time%TYPE;
BEGIN
  SELECT incident_date, incident_time INTO v_date, v_time
  FROM   incident
  WHERE  incident_id = p_incident_id;

  RETURN TO_DATE(TO_CHAR(v_date, 'YYYY-MM-DD') || ' ' || v_time, 'YYYY-MM-DD HH24:MI');
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'Incident "' || p_incident_id || '" does not exist.');
END fn_incident_start;
/
SHOW ERRORS
