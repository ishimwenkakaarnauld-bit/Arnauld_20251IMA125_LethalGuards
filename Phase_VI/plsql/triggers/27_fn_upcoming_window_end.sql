-- ============================================================
-- File    : plsql/triggers/27_fn_upcoming_window_end.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Function: last day of the 'upcoming month' window
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- DEFINITION used everywhere (function, view, report): the upcoming month is the window from the given day to the
-- LAST DAY OF THE NEXT CALENDAR MONTH. Example: on 13-DEC-2026 the window ends on 31-JAN-2027.
-- ADD_MONTHS and LAST_DAY handle month ends and the year change (December -> January), so the window rolls forward
-- by itself: on 31-DEC the window ends on 31-JAN, on 31-JAN it ends on 28-FEB (29-FEB in a leap year).
CREATE OR REPLACE FUNCTION fn_upcoming_window_end (
  p_date  IN DATE)
RETURN DATE
IS
BEGIN
  RETURN LAST_DAY(ADD_MONTHS(TRUNC(p_date), 1));
END fn_upcoming_window_end;
/
SHOW ERRORS
