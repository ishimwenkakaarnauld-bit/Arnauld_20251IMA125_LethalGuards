-- ============================================================
-- File    : plsql/triggers/00_rule_switch.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Switch the weekday/holiday triggers ON or OFF (administrator only, for loading data on a weekday)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- The rule blocks ALL data changes Monday-Friday, including the data-loading and test scripts of Phases IV and V.
-- To run those scripts on a weekday, either (a) pretend it is a weekend:  EXEC prc_set_simulated_date(DATE '2026-12-19');
-- and clear it afterwards:  EXEC prc_clear_simulated_date;  or (b) switch the triggers off, as below, and switch them
-- on again straight afterwards. Every switch is a DDL change that the DBA can audit.
-- Remove the leading "-- " from ONE of the two blocks.

-- SWITCH OFF
-- BEGIN
--   FOR t IN (SELECT trigger_name FROM user_triggers WHERE trigger_name LIKE 'TRG\_%\_DML\_RULE' ESCAPE '\') LOOP
--     EXECUTE IMMEDIATE 'ALTER TRIGGER ' || t.trigger_name || ' DISABLE';
--   END LOOP;
-- END;
-- /

-- SWITCH ON
-- BEGIN
--   FOR t IN (SELECT trigger_name FROM user_triggers WHERE trigger_name LIKE 'TRG\_%\_DML\_RULE' ESCAPE '\') LOOP
--     EXECUTE IMMEDIATE 'ALTER TRIGGER ' || t.trigger_name || ' ENABLE';
--   END LOOP;
-- END;
-- /

SELECT trigger_name, table_name, status FROM user_triggers ORDER BY table_name;
