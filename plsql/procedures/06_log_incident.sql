-- ============================================================
-- File    : plsql/procedures/06_log_incident.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Procedure - record a new incident from the control room (validates every input, returns the new id)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

-- No COMMIT here: the calling program decides when the work is final.
CREATE OR REPLACE PROCEDURE log_incident (
  p_site_id       IN  incident.site_id%TYPE,
  p_type_id       IN  incident.type_id%TYPE,
  p_source_id     IN  incident.source_id%TYPE,
  p_severity      IN  incident.severity%TYPE,
  p_incident_date IN  incident.incident_date%TYPE DEFAULT SYSDATE,
  p_incident_time IN  incident.incident_time%TYPE DEFAULT NULL,
  p_incident_id   OUT incident.incident_id%TYPE
)
IS
  e_check_violated EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_check_violated, -2290);

  v_count  PLS_INTEGER;
  v_sla    NUMBER;
  v_time   incident.incident_time%TYPE := NVL(p_incident_time, TO_CHAR(SYSDATE, 'HH24:MI'));
  v_new_id incident.incident_id%TYPE;
BEGIN
  SELECT COUNT(*) INTO v_count FROM site WHERE site_id = p_site_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20001, 'Site ' || p_site_id || ' does not exist.');
  END IF;

  SELECT COUNT(*) INTO v_count FROM incident_type WHERE type_id = p_type_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20002, 'Incident type ' || p_type_id || ' does not exist.');
  END IF;

  IF p_source_id IS NOT NULL THEN
    SELECT COUNT(*) INTO v_count FROM alert_source WHERE source_id = p_source_id;
    IF v_count = 0 THEN
      RAISE_APPLICATION_ERROR(-20002, 'Alert source ' || p_source_id || ' does not exist.');
    END IF;
  END IF;

  v_sla := fn_sla_minutes(p_severity);   -- raises -20003 when the severity is not recognised

  IF NOT REGEXP_LIKE(v_time, '^([01][0-9]|2[0-3]):[0-5][0-9]$') THEN
    RAISE_APPLICATION_ERROR(-20015, 'Time "' || v_time || '" is not a valid HH24:MI time (00:00 to 23:59).');
  END IF;

  v_new_id := 'N' || LPAD(seq_incident_no.NEXTVAL, 6, '0');

  INSERT INTO incident (incident_id, site_id, type_id, source_id, incident_date, incident_time, severity)
  VALUES (v_new_id, p_site_id, p_type_id, p_source_id, p_incident_date, v_time, p_severity);
  -- status ('Under Review') and police_called ('N') come from the column defaults

  p_incident_id := v_new_id;
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20016, 'Incident id ' || v_new_id || ' already exists. Please try again.');
  WHEN e_check_violated THEN
    RAISE_APPLICATION_ERROR(-20017, 'A value breaks a business rule (for example the date must be 2020-01-01 or later).');
END log_incident;
/
SHOW ERRORS
