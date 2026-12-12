-- ============================================================
-- File    : plsql/functions/04_fn_guard_is_available.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Function - can this guard take one more open incident? Returns Y or N (works inside SQL too)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

CREATE OR REPLACE FUNCTION fn_guard_is_available (
  p_guard_id IN guard.guard_id%TYPE
) RETURN VARCHAR2
IS
  v_exists NUMBER;
  v_open   NUMBER;
  v_max    app_config.config_value%TYPE;
BEGIN
  SELECT COUNT(*) INTO v_exists FROM guard WHERE guard_id = p_guard_id;
  IF v_exists = 0 THEN
    RAISE_APPLICATION_ERROR(-20006, 'Guard "' || p_guard_id || '" does not exist.');
  END IF;

  v_max := fn_get_config_num('MAX_OPEN_PER_GUARD');

  SELECT COUNT(*) INTO v_open
  FROM   incident_guard ig
  JOIN   incident i ON i.incident_id = ig.incident_id
  WHERE  ig.guard_id = p_guard_id
  AND    i.status IN ('Under Review', 'Escalated');

  RETURN CASE WHEN v_open < v_max THEN 'Y' ELSE 'N' END;
END fn_guard_is_available;
/
SHOW ERRORS
