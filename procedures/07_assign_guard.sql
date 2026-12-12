-- ============================================================
-- File    : plsql/procedures/07_assign_guard.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Procedure - put a guard on an open incident as Lead or Backup (one Lead per incident, workload limit)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

-- No COMMIT here: the calling program decides when the work is final.
CREATE OR REPLACE PROCEDURE assign_guard (
  p_incident_id IN incident_guard.incident_id%TYPE,
  p_guard_id    IN incident_guard.guard_id%TYPE,
  p_guard_role  IN incident_guard.guard_role%TYPE DEFAULT 'Backup'
)
IS
  v_status incident.status%TYPE;
  v_count  PLS_INTEGER;
BEGIN
  BEGIN
    SELECT status INTO v_status FROM incident WHERE incident_id = p_incident_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20004, 'Incident "' || p_incident_id || '" does not exist.');
  END;

  IF v_status NOT IN ('Under Review', 'Escalated') THEN
    RAISE_APPLICATION_ERROR(-20005, 'Incident ' || p_incident_id || ' is already ' || v_status || ' and cannot be changed.');
  END IF;

  IF p_guard_role NOT IN ('Lead', 'Backup') THEN
    RAISE_APPLICATION_ERROR(-20018, 'Role "' || p_guard_role || '" is not valid. Use Lead or Backup.');
  END IF;

  SELECT COUNT(*) INTO v_count FROM guard WHERE guard_id = p_guard_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20006, 'Guard "' || p_guard_id || '" does not exist.');
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM   incident_guard
  WHERE  incident_id = p_incident_id AND guard_id = p_guard_id;
  IF v_count > 0 THEN
    RAISE_APPLICATION_ERROR(-20009, 'Guard ' || p_guard_id || ' is already assigned to incident ' || p_incident_id || '.');
  END IF;

  IF fn_guard_is_available(p_guard_id) = 'N' THEN
    RAISE_APPLICATION_ERROR(-20007, 'Guard ' || p_guard_id || ' already has the maximum number of open incidents.');
  END IF;

  IF p_guard_role = 'Lead' THEN
    SELECT COUNT(*) INTO v_count
    FROM   incident_guard
    WHERE  incident_id = p_incident_id AND guard_role = 'Lead';
    IF v_count > 0 THEN
      RAISE_APPLICATION_ERROR(-20008, 'Incident ' || p_incident_id || ' already has a Lead guard.');
    END IF;
  END IF;

  INSERT INTO incident_guard (incident_id, guard_id, guard_role)
  VALUES (p_incident_id, p_guard_id, p_guard_role);
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN   -- two users racing for the same guard or the same Lead slot
    RAISE_APPLICATION_ERROR(-20009, 'Someone else just assigned this guard or Lead to incident ' || p_incident_id || '. Refresh and retry.');
END assign_guard;
/
SHOW ERRORS
