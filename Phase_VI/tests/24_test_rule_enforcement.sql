-- ============================================================
-- File    : tests/24_test_rule_enforcement.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Tests: weekday, weekend and holiday behaviour, boundaries, messages and fail-closed (simulated dates)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
SHOW USER
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

-- The rule depends on the date, so each test sets a SIMULATED date (a Monday, a Saturday, a holiday...).
-- 2026-12-14 Mon | 12-16 Wed | 12-18 Fri | 12-19 Sat | 12-20 Sun | 12-21 Mon | 12-25 Fri (holiday) | 12-26 Sat (holiday)
-- 2026-12-31 Thu | 2027-01-01 Fri (holiday) | 01-02 Sat (holiday) | 01-03 Sun
-- Every change is rolled back; the audit rows stay (they are written by an autonomous transaction).
DECLARE
  v_actual  VARCHAR2(200);
  v_msg     VARCHAR2(4000);
  v_site    site.site_id%TYPE;
  v_type    incident_type.type_id%TYPE;
BEGIN
  SELECT MIN(site_id) INTO v_site FROM site;
  SELECT MIN(type_id) INTO v_type FROM incident_type;
  prc_set_simulated_date(DATE '2026-12-14');
  -- NORMAL | INSERT on CLIENT on a Monday is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'INSERT on CLIENT on a Monday is denied', 'ERR-20101', v_actual);
  prc_set_simulated_date(DATE '2026-12-14');
  -- NORMAL | UPDATE on CLIENT on a Monday is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      UPDATE client SET client_sector = client_sector WHERE client_id = -1;
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'UPDATE on CLIENT on a Monday is denied', 'ERR-20101', v_actual);
  prc_set_simulated_date(DATE '2026-12-14');
  -- NORMAL | DELETE on CLIENT on a Monday is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      DELETE FROM client WHERE client_id = -1;
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'DELETE on CLIENT on a Monday is denied', 'ERR-20101', v_actual);
  prc_set_simulated_date(DATE '2026-12-14');
  -- NORMAL | INSERT on INCIDENT (compound trigger) on a Monday is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO incident (incident_id, site_id, type_id, incident_date, incident_time, severity) VALUES ('INC-T6001', v_site, v_type, DATE '2030-01-01', '10:00', 'Low');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'INSERT on INCIDENT (compound trigger) on a Monday is denied', 'ERR-20101', v_actual);
  prc_set_simulated_date(DATE '2026-12-14');
  -- NORMAL | UPDATE on INCIDENT (compound trigger) on a Monday is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      UPDATE incident SET status = status WHERE incident_id = 'NONE';
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'UPDATE on INCIDENT (compound trigger) on a Monday is denied', 'ERR-20101', v_actual);
  prc_set_simulated_date(DATE '2026-12-14');
  -- NORMAL | DELETE on INCIDENT (compound trigger) on a Monday is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      DELETE FROM incident WHERE incident_id = 'NONE';
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'DELETE on INCIDENT (compound trigger) on a Monday is denied', 'ERR-20101', v_actual);
  prc_set_simulated_date(DATE '2026-12-16');
  -- NORMAL | INSERT on INCIDENT_GUARD on a Wednesday is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO incident_guard (incident_id, guard_id, guard_role) VALUES ('NONE', 'NONE', 'Backup');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'INSERT on INCIDENT_GUARD on a Wednesday is denied', 'ERR-20101', v_actual);
  prc_set_simulated_date(DATE '2026-12-19');
  -- NORMAL | INSERT on CLIENT on a Saturday is allowed
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'INSERT on CLIENT on a Saturday is allowed', 'ALLOWED', v_actual);
  prc_set_simulated_date(DATE '2026-12-19');
  -- NORMAL | UPDATE on CLIENT on a Saturday is allowed
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      UPDATE client SET client_sector = client_sector WHERE client_id = -1;
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'UPDATE on CLIENT on a Saturday is allowed', 'ALLOWED', v_actual);
  prc_set_simulated_date(DATE '2026-12-19');
  -- NORMAL | DELETE on CLIENT on a Saturday is allowed
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      DELETE FROM client WHERE client_id = -1;
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'DELETE on CLIENT on a Saturday is allowed', 'ALLOWED', v_actual);
  prc_set_simulated_date(DATE '2026-12-19');
  -- NORMAL | INSERT on INCIDENT (compound trigger) on a Saturday is allowed
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO incident (incident_id, site_id, type_id, incident_date, incident_time, severity) VALUES ('INC-T6001', v_site, v_type, DATE '2030-01-01', '10:00', 'Low');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'INSERT on INCIDENT (compound trigger) on a Saturday is allowed', 'ALLOWED', v_actual);
  prc_set_simulated_date(DATE '2026-12-20');
  -- NORMAL | INSERT on CLIENT on a Sunday is allowed
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'INSERT on CLIENT on a Sunday is allowed', 'ALLOWED', v_actual);
  prc_set_simulated_date(DATE '2026-12-18');
  -- EDGE | Friday (last weekday) is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'EDGE', 'Friday (last weekday) is denied', 'ERR-20101', v_actual);
  prc_set_simulated_date(DATE '2026-12-19');
  -- EDGE | Saturday right after Friday is allowed
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'EDGE', 'Saturday right after Friday is allowed', 'ALLOWED', v_actual);
  prc_set_simulated_date(DATE '2026-12-21');
  -- EDGE | Monday right after the weekend is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'EDGE', 'Monday right after the weekend is denied', 'ERR-20101', v_actual);
  prc_set_simulated_date(DATE '2026-12-31');
  -- EDGE | last day of the year (Thursday 31 Dec) is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'EDGE', 'last day of the year (Thursday 31 Dec) is denied', 'ERR-20101', v_actual);
  prc_set_simulated_date(DATE '2026-12-26');
  -- NORMAL | INSERT on CLIENT on Boxing Day (a Saturday holiday) is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'INSERT on CLIENT on Boxing Day (a Saturday holiday) is denied', 'ERR-20102', v_actual);
  prc_set_simulated_date(DATE '2026-12-26');
  -- NORMAL | UPDATE on CLIENT on Boxing Day (a Saturday holiday) is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      UPDATE client SET client_sector = client_sector WHERE client_id = -1;
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'UPDATE on CLIENT on Boxing Day (a Saturday holiday) is denied', 'ERR-20102', v_actual);
  prc_set_simulated_date(DATE '2026-12-26');
  -- NORMAL | DELETE on CLIENT on Boxing Day (a Saturday holiday) is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      DELETE FROM client WHERE client_id = -1;
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'DELETE on CLIENT on Boxing Day (a Saturday holiday) is denied', 'ERR-20102', v_actual);
  prc_set_simulated_date(DATE '2026-12-26');
  -- NORMAL | INSERT on INCIDENT (compound trigger) on a holiday is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO incident (incident_id, site_id, type_id, incident_date, incident_time, severity) VALUES ('INC-T6001', v_site, v_type, DATE '2030-01-01', '10:00', 'Low');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'INSERT on INCIDENT (compound trigger) on a holiday is denied', 'ERR-20102', v_actual);
  prc_set_simulated_date(DATE '2026-12-25');
  -- EDGE | holiday that falls on a weekday (Christmas, Friday) is reported as a holiday
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'EDGE', 'holiday that falls on a weekday (Christmas, Friday) is reported as a holiday', 'ERR-20102', v_actual);
  prc_set_simulated_date(DATE '2027-01-01');
  -- EDGE | New Year''s Day (year change, Friday) is denied as a holiday
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'EDGE', 'New Year''s Day (year change, Friday) is denied as a holiday', 'ERR-20102', v_actual);
  prc_set_simulated_date(DATE '2027-01-02');
  -- EDGE | Day after New Year (Saturday holiday) is denied
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'EDGE', 'Day after New Year (Saturday holiday) is denied', 'ERR-20102', v_actual);
  prc_set_simulated_date(DATE '2027-01-03');
  -- EDGE | Sunday after the holidays (3 Jan 2027) is allowed
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'EDGE', 'Sunday after the holidays (3 Jan 2027) is allowed', 'ALLOWED', v_actual);
  prc_set_simulated_date(DATE '2026-12-14');
  -- NORMAL | weekday message names the rule and the day
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'NO ERROR';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  v_actual := CASE WHEN v_msg LIKE '%weekdays%' AND v_msg LIKE '%Monday%' AND v_msg LIKE '%Saturday or Sunday%' THEN 'CLEAR' ELSE 'UNCLEAR: ' || SUBSTR(v_msg, 1, 120) END;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'weekday message names the rule and the day', 'CLEAR', v_actual);
  prc_set_simulated_date(DATE '2026-12-26');
  -- NORMAL | holiday message names the holiday
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'NO ERROR';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  v_actual := CASE WHEN v_msg LIKE '%public holiday%' AND v_msg LIKE '%Boxing Day%' THEN 'CLEAR' ELSE 'UNCLEAR: ' || SUBSTR(v_msg, 1, 120) END;
  prc_log_test('weekday/holiday rule', 'NORMAL', 'holiday message names the holiday', 'CLEAR', v_actual);

  -- fail closed: a broken test date must deny the change, not allow it
  UPDATE app_config SET config_value = 'not-a-date' WHERE config_key = 'SIMULATED_DATE';
  COMMIT;

  -- INVALID | if the rule cannot be checked the change is denied (fail closed)
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('weekday/holiday rule', 'INVALID', 'if the rule cannot be checked the change is denied (fail closed)', 'ERR-20103', v_actual);

  prc_clear_simulated_date;
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('Rule tests finished. Run tests/22_test_report.sql to see the results.');
END;
/
-- Make sure no test date is left behind
EXEC prc_clear_simulated_date;
