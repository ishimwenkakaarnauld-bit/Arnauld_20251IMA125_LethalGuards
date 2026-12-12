-- ============================================================
-- File    : plsql/functions/05_fn_calc_incident_cost.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Function - standard cost in RWF of an incident: severity base + guards + equipment
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

CREATE OR REPLACE FUNCTION fn_calc_incident_cost (
  p_incident_id IN incident.incident_id%TYPE
) RETURN NUMBER
IS
  v_severity incident.severity%TYPE;
  v_guards   NUMBER;
  v_items    NUMBER;
BEGIN
  SELECT severity INTO v_severity FROM incident WHERE incident_id = p_incident_id;

  SELECT COUNT(*) INTO v_guards FROM incident_guard     WHERE incident_id = p_incident_id;
  SELECT COUNT(*) INTO v_items  FROM incident_equipment WHERE incident_id = p_incident_id;

  RETURN fn_get_config_num('COST_BASE_' || UPPER(v_severity))
       + v_guards * fn_get_config_num('COST_PER_GUARD')
       + v_items  * fn_get_config_num('COST_PER_EQUIPMENT');
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20004, 'Incident "' || p_incident_id || '" does not exist.');
END fn_calc_incident_cost;
/
SHOW ERRORS
