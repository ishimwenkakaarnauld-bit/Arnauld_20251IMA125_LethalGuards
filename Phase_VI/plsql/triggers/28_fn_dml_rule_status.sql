-- ============================================================
-- File    : plsql/triggers/28_fn_dml_rule_status.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Function (Task 2): is the given day a weekday or a holiday? Returns ALLOWED, WEEKDAY or HOLIDAY
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- Business rule: employees cannot INSERT, UPDATE or DELETE on weekdays (Monday-Friday) or on public holidays
-- of the upcoming month (see fn_upcoming_window_end). A holiday is checked first, so a holiday that falls on a
-- weekday is reported as HOLIDAY.
-- The weekday is found with TRUNC(date,'IW') (Monday of the ISO week), so the result does not depend on the
-- database language or territory settings: 0 = Monday ... 4 = Friday, 5 = Saturday, 6 = Sunday.
-- Parameter: p_date (IN), NULL means "today" as given by fn_rule_today.
-- Error codes: -20099 unexpected error (logged). Callers treat any error as DENIED (fail closed).
CREATE OR REPLACE FUNCTION fn_dml_rule_status (
  p_date  IN DATE DEFAULT NULL)
RETURN VARCHAR2
IS
  v_day      DATE;
  v_holiday  NUMBER;
  v_code     NUMBER;
  v_msg      VARCHAR2(4000);
BEGIN
  v_day := TRUNC(NVL(p_date, fn_rule_today));

  SELECT COUNT(*)
  INTO   v_holiday
  FROM   holidays
  WHERE  holiday_date = v_day
  AND    holiday_date BETWEEN v_day AND fn_upcoming_window_end(v_day);   -- only holidays inside the upcoming window count

  IF v_holiday > 0 THEN
    RETURN 'HOLIDAY';
  ELSIF v_day - TRUNC(v_day, 'IW') <= 4 THEN
    RETURN 'WEEKDAY';
  END IF;
  RETURN 'ALLOWED';                                    -- Saturday or Sunday that is not a holiday
EXCEPTION
  WHEN OTHERS THEN
    v_code := SQLCODE;
    v_msg  := SQLERRM;
    IF v_code BETWEEN -20999 AND -20000 THEN
      RAISE;
    ELSE
      prc_log_error('fn_dml_rule_status', v_code, v_msg, 'date=' || TO_CHAR(p_date, 'YYYY-MM-DD'));
      RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in fn_dml_rule_status. Details were written to error_log.');
    END IF;
END fn_dml_rule_status;
/
SHOW ERRORS
