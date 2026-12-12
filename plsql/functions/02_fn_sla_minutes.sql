-- ============================================================
-- File    : plsql/functions/02_fn_sla_minutes.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Function - minutes allowed to respond to an incident of a given severity
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

CREATE OR REPLACE FUNCTION fn_sla_minutes (
  p_severity IN incident.severity%TYPE
) RETURN NUMBER
IS
BEGIN
  RETURN fn_get_config_num('SLA_MIN_' || UPPER(p_severity));
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE = -20014 THEN   -- no setting for this word, so the severity itself is wrong
      RAISE_APPLICATION_ERROR(-20003, 'Unknown severity "' || p_severity || '". Use Low, Medium, High or Critical.');
    ELSE
      RAISE;
    END IF;
END fn_sla_minutes;
/
SHOW ERRORS
