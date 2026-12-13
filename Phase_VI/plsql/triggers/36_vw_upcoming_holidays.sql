-- ============================================================
-- File    : plsql/triggers/36_vw_upcoming_holidays.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : View: holidays inside the upcoming-month window
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- Uses the same window as the rule (fn_upcoming_window_end), so managers see exactly which days will be blocked.
CREATE OR REPLACE VIEW vw_upcoming_holidays AS
SELECT holiday_date,
       holiday_name,
       TO_CHAR(holiday_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') AS weekday,
       holiday_date - fn_rule_today                            AS days_away
FROM   holidays
WHERE  holiday_date BETWEEN fn_rule_today AND fn_upcoming_window_end(fn_rule_today);

SELECT * FROM vw_upcoming_holidays ORDER BY holiday_date;
