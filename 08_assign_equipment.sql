-- ============================================================
-- File    : plsql/procedures/08_assign_equipment.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Procedure - record equipment used on an open incident
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

-- No COMMIT here: the calling program decides when the work is final.
CREATE OR REPLACE PROCEDURE assign_equipment (
  p_incident_id  IN incident_equipment.incident_id%TYPE,
  p_equipment_id IN incident_equipment.equipment_id%TYPE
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

  SELECT COUNT(*) INTO v_count FROM equipment WHERE equipment_id = p_equipment_id;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20010, 'Equipment ' || p_equipment_id || ' does not exist.');
  END IF;

  SELECT COUNT(*) INTO v_count
  FROM   incident_equipment
  WHERE  incident_id = p_incident_id AND equipment_id = p_equipment_id;
  IF v_count > 0 THEN
    RAISE_APPLICATION_ERROR(-20011, 'Equipment ' || p_equipment_id || ' is already recorded on incident ' || p_incident_id || '.');
  END IF;

  INSERT INTO incident_equipment (incident_id, equipment_id)
  VALUES (p_incident_id, p_equipment_id);
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20011, 'Equipment ' || p_equipment_id || ' is already recorded on incident ' || p_incident_id || '.');
END assign_equipment;
/
SHOW ERRORS
