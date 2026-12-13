-- ============================================================
-- File    : plsql/triggers/29_fn_denial_message.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Function: the clear message shown to a user when a change is denied
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- Error codes: none raised to the user; if the holiday name cannot be read, a generic holiday message is returned.
CREATE OR REPLACE FUNCTION fn_denial_message (
  p_status  IN VARCHAR2,
  p_date    IN DATE)
RETURN VARCHAR2
IS
  v_name  holidays.holiday_name%TYPE;
  v_text  VARCHAR2(20);
BEGIN
  v_text := TRIM(TO_CHAR(p_date, 'Day', 'NLS_DATE_LANGUAGE=ENGLISH')) || ' ' || TO_CHAR(p_date, 'DD-MON-YYYY', 'NLS_DATE_LANGUAGE=ENGLISH');
  IF p_status = 'HOLIDAY' THEN
    BEGIN
      SELECT holiday_name INTO v_name FROM holidays WHERE holiday_date = TRUNC(p_date);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN v_name := 'a public holiday';
    END;
    RETURN 'DENIED: ' || v_text || ' is a public holiday (' || v_name || '). INSERT, UPDATE and DELETE are not allowed on public holidays.';
  END IF;
  RETURN 'DENIED: INSERT, UPDATE and DELETE are not allowed on weekdays (Monday to Friday). Today is '
         || v_text || '. Please try again on Saturday or Sunday.';
END fn_denial_message;
/
SHOW ERRORS
