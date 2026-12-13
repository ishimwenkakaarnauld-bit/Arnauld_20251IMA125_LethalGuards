-- ============================================================
-- File    : tests/25_test_audit_log.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Tests: every attempt, allowed or denied, appears in the audit log with the user's name
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
SHOW USER

DECLARE
  v_actual  VARCHAR2(200);
  v_msg     VARCHAR2(4000);
  v_site    site.site_id%TYPE;
  v_type    incident_type.type_id%TYPE;
  v_before  NUMBER;
  v_after   NUMBER;
BEGIN
  SELECT MIN(site_id) INTO v_site FROM site;
  SELECT MIN(type_id) INTO v_type FROM incident_type;
  prc_set_simulated_date(DATE '2026-12-14');
  SELECT COUNT(*) INTO v_before FROM dml_audit_log WHERE table_name = 'CLIENT' AND result = 'DENIED';

  -- NORMAL | a denied attempt is saved in the audit log even though the change was cancelled and rolled back
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      v_actual := 'NO ERROR';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  SELECT COUNT(*) INTO v_after FROM dml_audit_log WHERE table_name = 'CLIENT' AND result = 'DENIED';
  v_actual := CASE WHEN v_after = v_before + 1 THEN 'PERSISTED' ELSE 'MISSING' END;
  prc_log_test('audit log', 'NORMAL', 'a denied attempt is saved in the audit log even though the change was cancelled and rolled back', 'PERSISTED', v_actual);

  -- NORMAL | the audit row holds the name of the user who tried
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      SELECT db_user INTO v_actual FROM dml_audit_log WHERE log_id = (SELECT MAX(log_id) FROM dml_audit_log WHERE table_name = 'CLIENT' AND result = 'DENIED');
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('audit log', 'NORMAL', 'the audit row holds the name of the user who tried', 'ARNAULD_ADMIN', v_actual);

  -- NORMAL | the denied row records the operation and a DENIED result
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      SELECT operation || ':' || result INTO v_actual FROM dml_audit_log WHERE log_id = (SELECT MAX(log_id) FROM dml_audit_log WHERE table_name = 'CLIENT');
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('audit log', 'NORMAL', 'the denied row records the operation and a DENIED result', 'INSERT:DENIED', v_actual);

  -- NORMAL | the denied row keeps the clear reason shown to the user
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      SELECT SUBSTR(reason, 1, 59) INTO v_actual FROM dml_audit_log WHERE log_id = (SELECT MAX(log_id) FROM dml_audit_log WHERE table_name = 'CLIENT');
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('audit log', 'NORMAL', 'the denied row keeps the clear reason shown to the user', 'DENIED: INSERT, UPDATE and DELETE are not allowed on weekdays', v_actual);
  prc_set_simulated_date(DATE '2026-12-19');
  -- NORMAL | an allowed attempt on CLIENT is logged as ALLOWED
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO client (client_name, client_sector) VALUES ('P6 TEST CLIENT', 'Test');
      SELECT result INTO v_actual FROM dml_audit_log WHERE log_id = (SELECT MAX(log_id) FROM dml_audit_log WHERE table_name = 'CLIENT');
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('audit log', 'NORMAL', 'an allowed attempt on CLIENT is logged as ALLOWED', 'ALLOWED', v_actual);

  -- NORMAL | the compound trigger logs one row with the number of rows changed (3 inserted)
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      INSERT INTO incident (incident_id, site_id, type_id, incident_date, incident_time, severity)
      SELECT 'INC-T6' || LPAD(LEVEL, 3, '0'), v_site, v_type, DATE '2030-01-01', '10:00', 'Low' FROM dual CONNECT BY LEVEL <= 3;
      SELECT TO_CHAR(rows_affected) INTO v_actual FROM dml_audit_log WHERE log_id = (SELECT MAX(log_id) FROM dml_audit_log WHERE table_name = 'INCIDENT');
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('audit log', 'NORMAL', 'the compound trigger logs one row with the number of rows changed (3 inserted)', '3', v_actual);

  -- EDGE | a statement that changes 0 rows is still logged (rows_affected = 0)
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      DELETE FROM incident WHERE incident_id = 'NONE';
      SELECT TO_CHAR(rows_affected) INTO v_actual FROM dml_audit_log WHERE log_id = (SELECT MAX(log_id) FROM dml_audit_log WHERE table_name = 'INCIDENT');
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('audit log', 'EDGE', 'a statement that changes 0 rows is still logged (rows_affected = 0)', '0', v_actual);

  -- INVALID | an audit row cannot be changed (append-only)
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      UPDATE dml_audit_log SET result = 'ALLOWED' WHERE log_id = (SELECT MAX(log_id) FROM dml_audit_log);
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('audit log', 'INVALID', 'an audit row cannot be changed (append-only)', 'ERR-20104', v_actual);

  -- INVALID | an audit row cannot be deleted (append-only)
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      DELETE FROM dml_audit_log WHERE log_id = (SELECT MAX(log_id) FROM dml_audit_log);
      v_actual := 'ALLOWED';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('audit log', 'INVALID', 'an audit row cannot be deleted (append-only)', 'ERR-20104', v_actual);

  prc_clear_simulated_date;
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('Audit tests finished. Run tests/22_test_report.sql to see the results.');
END;
/
EXEC prc_clear_simulated_date;
