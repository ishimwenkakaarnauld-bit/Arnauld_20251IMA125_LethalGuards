-- ============================================================
-- File    : plsql/procedures/09_close_incident.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Procedure - close an open incident as Resolved or False Alarm, filling in the standard cost when none is given
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

-- p_cost_rwf is IN OUT: pass NULL to let the system calculate the standard cost; the value used comes back to the caller.
-- No COMMIT here: the calling program decides when the work is final.
CREATE OR REPLACE PROCEDURE close_incident (
  p_incident_id      IN     incident.incident_id%TYPE,
  p_new_status       IN     incident.status%TYPE,
  p_response_minutes IN     incident.response_minutes%TYPE,
  p_cost_rwf         IN OUT incident.cost_rwf%TYPE
)
IS
  e_check_violated EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_check_violated, -2290);

  v_status incident.status%TYPE;
  v_leads  PLS_INTEGER;
BEGIN
  IF p_new_status NOT IN ('Resolved', 'False Alarm') THEN
    RAISE_APPLICATION_ERROR(-20012, 'An incident can only be closed as Resolved or False Alarm, not "' || p_new_status || '".');
  END IF;

  BEGIN
    SELECT status INTO v_status FROM incident WHERE incident_id = p_incident_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20004, 'Incident "' || p_incident_id || '" does not exist.');
  END;

  IF v_status NOT IN ('Under Review', 'Escalated') THEN
    RAISE_APPLICATION_ERROR(-20005, 'Incident ' || p_incident_id || ' is already ' || v_status || ' and cannot be changed.');
  END IF;

  IF p_new_status = 'Resolved' THEN
    SELECT COUNT(*) INTO v_leads
    FROM   incident_guard
    WHERE  incident_id = p_incident_id AND guard_role = 'Lead';
    IF v_leads = 0 THEN
      RAISE_APPLICATION_ERROR(-20013, 'Incident ' || p_incident_id || ' cannot be Resolved without a Lead guard.');
    END IF;
  END IF;

  IF p_response_minutes IS NOT NULL AND p_response_minutes <= 0 THEN
    RAISE_APPLICATION_ERROR(-20019, 'Response minutes must be greater than zero.');
  END IF;
  IF p_cost_rwf IS NOT NULL AND p_cost_rwf < 0 THEN
    RAISE_APPLICATION_ERROR(-20019, 'Cost cannot be negative.');
  END IF;

  IF p_cost_rwf IS NULL THEN
    p_cost_rwf := fn_calc_incident_cost(p_incident_id);
  END IF;

  UPDATE incident
  SET    status           = p_new_status,
         response_minutes = NVL(p_response_minutes, response_minutes),
         cost_rwf         = p_cost_rwf
  WHERE  incident_id = p_incident_id;
EXCEPTION
  WHEN e_check_violated THEN
    RAISE_APPLICATION_ERROR(-20017, 'A value breaks a business rule (check constraint). Check minutes and cost.');
END close_incident;
/
SHOW ERRORS
