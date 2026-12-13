-- ============================================================
-- File    : plsql/triggers/31_prc_enforce_dml_rule.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Procedure: apply the weekday/holiday rule, log the attempt, and block it with a clear message
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- Called by every trigger. Steps: find today's status, log the attempt, raise an error if denied.
-- Parameters: p_table, p_operation (IN); p_log_allowed (IN) = FALSE for the compound trigger, which logs an
-- allowed statement itself after it has run (so it can record how many rows were changed).
-- Error codes: -20101 weekday, -20102 holiday, -20103 rule could not be checked (denied for safety), -20105 audit failure.
CREATE OR REPLACE PROCEDURE prc_enforce_dml_rule (
  p_table        IN VARCHAR2,
  p_operation    IN VARCHAR2,
  p_log_allowed  IN BOOLEAN DEFAULT TRUE)
IS
  v_day     DATE;
  v_status  VARCHAR2(10);
  v_msg     VARCHAR2(500);
  v_code    NUMBER;
  v_errmsg  VARCHAR2(4000);
BEGIN
  v_day    := fn_rule_today;
  v_status := fn_dml_rule_status(v_day);

  IF v_status = 'ALLOWED' THEN
    IF p_log_allowed THEN
      prc_log_dml_attempt(p_table, p_operation, 'ALLOWED', 'Weekend and not a public holiday', NULL);
    END IF;
    RETURN;
  END IF;

  v_msg := fn_denial_message(v_status, v_day);
  prc_log_dml_attempt(p_table, p_operation, 'DENIED', v_msg, 0);          -- logged BEFORE the error cancels the statement
  IF v_status = 'HOLIDAY' THEN
    RAISE_APPLICATION_ERROR(-20102, v_msg);
  ELSE
    RAISE_APPLICATION_ERROR(-20101, v_msg);
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    v_code   := SQLCODE;
    v_errmsg := SQLERRM;
    IF v_code IN (-20101, -20102) THEN
      RAISE;
    ELSE
      -- the rule itself failed: deny, record it, and give the user a clear message
      BEGIN
        prc_log_dml_attempt(p_table, p_operation, 'DENIED', 'Rule check failed: ' || SUBSTR(v_errmsg, 1, 200), 0);
      EXCEPTION
        WHEN OTHERS THEN NULL;
      END;
      prc_log_error('prc_enforce_dml_rule', v_code, v_errmsg, p_table || ' ' || p_operation);
      RAISE_APPLICATION_ERROR(-20103, 'The weekday/holiday rule could not be checked, so the change was denied for safety.');
    END IF;
END prc_enforce_dml_rule;
/
SHOW ERRORS
