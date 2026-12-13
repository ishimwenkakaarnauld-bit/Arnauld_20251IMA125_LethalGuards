-- ============================================================
-- File    : plsql/triggers/26_prc_simulated_date.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Procedures: set and clear the test date used by the rule (administrator only)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- Used only by the test scripts. Granted to nobody except the administrator (see 37_security_roles_users.sql).
-- Error codes: -20006 missing date, -20099 unexpected error.
CREATE OR REPLACE PROCEDURE prc_set_simulated_date (
  p_date  IN DATE)
IS
  v_code  NUMBER;
  v_msg   VARCHAR2(4000);
BEGIN
  IF p_date IS NULL THEN
    RAISE_APPLICATION_ERROR(-20006, 'A date is required.');
  END IF;
  MERGE INTO app_config c
  USING (SELECT 'SIMULATED_DATE' AS config_key, TO_CHAR(TRUNC(p_date), 'YYYY-MM-DD') AS config_value FROM dual) s
  ON    (c.config_key = s.config_key)
  WHEN MATCHED THEN UPDATE SET c.config_value = s.config_value
  WHEN NOT MATCHED THEN INSERT (config_key, config_value, description)
       VALUES (s.config_key, s.config_value, 'TEST ONLY: date the weekday/holiday rule pretends it is');
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    v_code := SQLCODE;
    v_msg  := SQLERRM;
    IF v_code BETWEEN -20999 AND -20000 THEN
      RAISE;
    ELSE
      prc_log_error('prc_set_simulated_date', v_code, v_msg, NULL);
      RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in prc_set_simulated_date. Details were written to error_log.');
    END IF;
END prc_set_simulated_date;
/
SHOW ERRORS

CREATE OR REPLACE PROCEDURE prc_clear_simulated_date
IS
  v_code  NUMBER;
  v_msg   VARCHAR2(4000);
BEGIN
  DELETE FROM app_config WHERE config_key = 'SIMULATED_DATE';
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    v_code := SQLCODE;
    v_msg  := SQLERRM;
    prc_log_error('prc_clear_simulated_date', v_code, v_msg, NULL);
    RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in prc_clear_simulated_date. Details were written to error_log.');
END prc_clear_simulated_date;
/
SHOW ERRORS
