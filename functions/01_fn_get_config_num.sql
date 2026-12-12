-- ============================================================
-- File    : plsql/functions/01_fn_get_config_num.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Function - read one numeric setting from APP_CONFIG (used by every other subprogram)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

CREATE OR REPLACE FUNCTION fn_get_config_num (
  p_key IN app_config.config_key%TYPE
) RETURN app_config.config_value%TYPE
IS
  v_value app_config.config_value%TYPE;
BEGIN
  SELECT config_value INTO v_value FROM app_config WHERE config_key = p_key;
  RETURN v_value;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20014, 'Setting "' || p_key || '" is missing from APP_CONFIG.');
END fn_get_config_num;
/
SHOW ERRORS
