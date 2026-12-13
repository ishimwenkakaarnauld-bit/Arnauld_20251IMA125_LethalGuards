-- ============================================================
-- File    : plsql/triggers/25_fn_rule_today.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Function: the date the rule uses (today, or a test date when one is set)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- WHY: the rule depends on the current date, so it cannot be tested on a normal weekday without a way to
-- pretend it is another day. The test date lives in app_config (key SIMULATED_DATE). Only the administrator can
-- change app_config; the key must be deleted (prc_clear_simulated_date) in normal use.
-- Error codes: -20099 unexpected error (for example a badly written SIMULATED_DATE). The rule then fails closed.
CREATE OR REPLACE FUNCTION fn_rule_today
RETURN DATE
IS
  v_value  app_config.config_value%TYPE;
  v_code   NUMBER;
  v_msg    VARCHAR2(4000);
BEGIN
  BEGIN
    SELECT config_value INTO v_value FROM app_config WHERE config_key = 'SIMULATED_DATE';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN TRUNC(SYSDATE);                          -- normal case: the real date
  END;
  RETURN TRUNC(TO_DATE(v_value, 'YYYY-MM-DD'));       -- test case: the simulated date
EXCEPTION
  WHEN OTHERS THEN
    v_code := SQLCODE;
    v_msg  := SQLERRM;
    prc_log_error('fn_rule_today', v_code, v_msg, 'SIMULATED_DATE is not a valid YYYY-MM-DD date');
    RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in fn_rule_today. Details were written to error_log.');
END fn_rule_today;
/
SHOW ERRORS
