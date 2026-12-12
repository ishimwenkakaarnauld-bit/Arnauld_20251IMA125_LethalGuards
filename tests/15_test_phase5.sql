-- ============================================================
-- File    : tests/15_test_phase5.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Self-checking tests: normal, edge and invalid inputs, plus the all-or-nothing transaction proof. Everything is rolled back at the end.
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO OFF
SET LINESIZE 220
SET SERVEROUTPUT ON SIZE UNLIMITED
SPOOL test_results.txt
SHOW USER
SHOW CON_NAME

-- Needs the Phase 4 data to be loaded (at least one site, incident type and equipment row).
-- Test guards TG01 to TG06 are created inside the test and removed by the final ROLLBACK.

DECLARE
  v_pass   PLS_INTEGER := 0;
  v_fail   PLS_INTEGER := 0;
  v_code   NUMBER;
  v_cost   incident.cost_rwf%TYPE;
  v_site   site.site_id%TYPE;
  v_type   incident_type.type_id%TYPE;
  v_equip  equipment.equipment_id%TYPE;
  v_inc1   incident.incident_id%TYPE;
  v_inc2   incident.incident_id%TYPE;
  v_inc3   incident.incident_id%TYPE;
  v_inc4   incident.incident_id%TYPE;
  v_inc5   incident.incident_id%TYPE;
  v_dummy  incident.incident_id%TYPE;
  v_text   VARCHAR2(500);
  v_n      PLS_INTEGER;
  v_n2     PLS_INTEGER;
  v_before PLS_INTEGER;
  v_after  PLS_INTEGER;

  PROCEDURE report (p_no IN NUMBER, p_desc IN VARCHAR2, p_expected IN VARCHAR2, p_actual IN VARCHAR2) IS
    v_result VARCHAR2(4);
  BEGIN
    IF p_expected = p_actual THEN
      v_result := 'PASS'; v_pass := v_pass + 1;
    ELSE
      v_result := 'FAIL'; v_fail := v_fail + 1;
    END IF;
    DBMS_OUTPUT.PUT_LINE('T' || LPAD(p_no, 2, '0') || ' ' || RPAD(p_desc, 62)
                         || ' | expected: ' || RPAD(p_expected, 14)
                         || ' | actual: '   || RPAD(NVL(p_actual, 'NULL'), 14) || ' | ' || v_result);
  END report;
BEGIN
  SELECT MIN(site_id)      INTO v_site  FROM site;
  SELECT MIN(type_id)      INTO v_type  FROM incident_type;
  SELECT MIN(equipment_id) INTO v_equip FROM equipment;

  FOR i IN 1 .. 6 LOOP
    INSERT INTO guard (guard_id, guard_rank) VALUES ('TG0' || i, 'Guard');
  END LOOP;

  DBMS_OUTPUT.PUT_LINE('---- A. NORMAL INPUTS (should succeed) ----');
  log_incident(p_site_id => v_site, p_type_id => v_type, p_source_id => NULL, p_severity => 'High', p_incident_id => v_inc1);
  report(1, 'log_incident creates a High incident and returns its id', 'CREATED', CASE WHEN v_inc1 IS NOT NULL THEN 'CREATED' ELSE 'NONE' END);

  SELECT status INTO v_text FROM incident WHERE incident_id = v_inc1;
  report(2, 'new incident starts as Under Review (column default)', 'Under Review', v_text);

  assign_guard(v_inc1, 'TG01', 'Lead');
  SELECT COUNT(*) INTO v_n FROM incident_guard WHERE incident_id = v_inc1;
  report(3, 'assign_guard Lead -> 1 guard on the incident', '1', TO_CHAR(v_n));

  assign_guard(v_inc1, 'TG02', 'Backup');
  SELECT COUNT(*) INTO v_n FROM incident_guard WHERE incident_id = v_inc1;
  report(4, 'assign_guard Backup -> 2 guards on the incident', '2', TO_CHAR(v_n));

  assign_equipment(v_inc1, v_equip);
  SELECT COUNT(*) INTO v_n FROM incident_equipment WHERE incident_id = v_inc1;
  report(5, 'assign_equipment -> 1 equipment row', '1', TO_CHAR(v_n));

  report(6, 'fn_calc_incident_cost High 100000 + 2 guards*15000 + 1 item*10000', '140000', TO_CHAR(fn_calc_incident_cost(v_inc1)));
  report(7, 'fn_guard_is_available for a guard with no open incidents', 'Y', fn_guard_is_available('TG05'));

  v_cost := NULL;
  close_incident(v_inc1, 'Resolved', 25, v_cost);
  report(8, 'close_incident fills the IN OUT cost when NULL was passed', '140000', TO_CHAR(v_cost));
  SELECT status || '/' || response_minutes INTO v_text FROM incident WHERE incident_id = v_inc1;
  report(9, 'incident is now Resolved with 25 response minutes', 'Resolved/25', v_text);

  DBMS_OUTPUT.PUT_LINE('---- B. EDGE CASES (boundaries of the business rules) ----');
  report(10, 'fn_sla_minutes(Critical) equals the configured 15', '15', TO_CHAR(fn_sla_minutes('Critical')));

  log_incident(p_site_id => v_site, p_type_id => v_type, p_source_id => NULL, p_severity => 'Low', p_incident_id => v_inc2);
  log_incident(p_site_id => v_site, p_type_id => v_type, p_source_id => NULL, p_severity => 'Low', p_incident_id => v_inc3);
  assign_guard(v_inc2, 'TG06', 'Backup');
  report(11, 'guard with 1 open incident (limit 2) is still available', 'Y', fn_guard_is_available('TG06'));
  assign_guard(v_inc3, 'TG06', 'Backup');
  report(12, 'guard with 2 open incidents (limit 2) is NOT available', 'N', fn_guard_is_available('TG06'));

  log_incident(p_site_id => v_site, p_type_id => v_type, p_source_id => NULL, p_severity => 'Low',
               p_incident_time => '23:59', p_incident_id => v_dummy);
  report(13, 'last valid minute of the day 23:59 is accepted', 'CREATED', CASE WHEN v_dummy IS NOT NULL THEN 'CREATED' ELSE 'NONE' END);

  -- Critical incident started 2020-01-02 10:00. Deadline is 15 minutes: exactly 15 is NOT late, 16 is late.
  log_incident(p_site_id => v_site, p_type_id => v_type, p_source_id => NULL, p_severity => 'Critical',
               p_incident_date => DATE '2020-01-02', p_incident_time => '10:00', p_incident_id => v_inc4);
  escalate_overdue_incidents(TO_DATE('2020-01-02 10:15', 'YYYY-MM-DD HH24:MI'), 'Y', v_n);
  report(14, 'cursor: exactly at the deadline (15 min) -> not escalated', '0', TO_CHAR(v_n));
  escalate_overdue_incidents(TO_DATE('2020-01-02 10:16', 'YYYY-MM-DD HH24:MI'), 'Y', v_n);
  report(15, 'cursor: one minute past the deadline (16 min) -> escalated', '1', TO_CHAR(v_n));

  escalate_overdue_incidents(SYSDATE, 'Y', v_n);
  incident_ops_pkg.escalate_overdue_bulk(SYSDATE, 'Y', v_n2);
  report(16, 'bulk version finds the same overdue count as the cursor', TO_CHAR(v_n), TO_CHAR(v_n2));

  DBMS_OUTPUT.PUT_LINE('---- C. INVALID INPUTS (must be rejected with the right error) ----');
  v_code := 0;
  BEGIN log_incident(p_site_id => -1, p_type_id => v_type, p_source_id => NULL, p_severity => 'Low', p_incident_id => v_dummy);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(17, 'log_incident with unknown site', '-20001', TO_CHAR(v_code));

  v_code := 0;
  BEGIN log_incident(p_site_id => v_site, p_type_id => -1, p_source_id => NULL, p_severity => 'Low', p_incident_id => v_dummy);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(18, 'log_incident with unknown incident type', '-20002', TO_CHAR(v_code));

  v_code := 0;
  BEGIN log_incident(p_site_id => v_site, p_type_id => v_type, p_source_id => NULL, p_severity => 'Extreme', p_incident_id => v_dummy);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(19, 'log_incident with severity Extreme', '-20003', TO_CHAR(v_code));

  v_code := 0;
  BEGIN log_incident(p_site_id => v_site, p_type_id => v_type, p_source_id => NULL, p_severity => 'Low',
                     p_incident_time => '25:61', p_incident_id => v_dummy);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(20, 'log_incident with time 25:61', '-20015', TO_CHAR(v_code));

  v_code := 0;
  BEGIN log_incident(p_site_id => v_site, p_type_id => v_type, p_source_id => NULL, p_severity => 'Low',
                     p_incident_date => DATE '2019-12-31', p_incident_time => '08:00', p_incident_id => v_dummy);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(21, 'log_incident with date before 2020 (CHECK constraint -> friendly error)', '-20017', TO_CHAR(v_code));

  v_code := 0;
  BEGIN assign_guard('NOPE', 'TG03', 'Backup');
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(22, 'assign_guard to an unknown incident', '-20004', TO_CHAR(v_code));

  v_code := 0;
  BEGIN assign_guard(v_inc2, 'ZZZ', 'Backup');
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(23, 'assign_guard with an unknown guard', '-20006', TO_CHAR(v_code));

  v_code := 0;
  BEGIN assign_guard(v_inc1, 'TG05', 'Backup');
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(24, 'assign_guard to a Resolved incident', '-20005', TO_CHAR(v_code));

  v_code := 0;
  BEGIN assign_guard(v_inc2, 'TG05', 'Boss');
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(25, 'assign_guard with role Boss', '-20018', TO_CHAR(v_code));

  v_code := 0;
  BEGIN assign_guard(v_inc2, 'TG06', 'Backup');
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(26, 'same guard assigned twice to one incident', '-20009', TO_CHAR(v_code));

  assign_guard(v_inc2, 'TG05', 'Lead');
  v_code := 0;
  BEGIN assign_guard(v_inc2, 'TG03', 'Lead');
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(27, 'second Lead on the same incident', '-20008', TO_CHAR(v_code));

  v_code := 0;
  BEGIN assign_guard(v_inc4, 'TG06', 'Backup');
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(28, 'guard who already holds 2 open incidents', '-20007', TO_CHAR(v_code));

  v_code := 0;
  BEGIN assign_equipment(v_inc2, -999);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(29, 'assign_equipment with an unknown equipment id', '-20010', TO_CHAR(v_code));

  assign_equipment(v_inc2, v_equip);
  v_code := 0;
  BEGIN assign_equipment(v_inc2, v_equip);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(30, 'same equipment recorded twice on one incident', '-20011', TO_CHAR(v_code));

  v_code := 0; v_cost := NULL;
  BEGIN close_incident(v_inc2, 'Escalated', 10, v_cost);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(31, 'close_incident with status Escalated', '-20012', TO_CHAR(v_code));

  v_code := 0; v_cost := NULL;
  BEGIN close_incident(v_inc3, 'Resolved', 10, v_cost);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(32, 'Resolve an incident that has no Lead guard', '-20013', TO_CHAR(v_code));

  v_code := 0; v_cost := -5;
  BEGIN close_incident(v_inc2, 'False Alarm', 10, v_cost);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(33, 'close_incident with a negative cost', '-20019', TO_CHAR(v_code));

  v_code := 0; v_cost := NULL;
  BEGIN close_incident(v_inc1, 'Resolved', 10, v_cost);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(34, 'close an incident that is already Resolved', '-20005', TO_CHAR(v_code));

  v_code := 0;
  BEGIN escalate_overdue_incidents(SYSDATE, 'X', v_n);
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(35, 'escalate_overdue_incidents with dry-run flag X', '-20020', TO_CHAR(v_code));

  DBMS_OUTPUT.PUT_LINE('---- D. TRANSACTIONS (a failed unit leaves the data unchanged) ----');
  log_incident(p_site_id => v_site, p_type_id => v_type, p_source_id => NULL, p_severity => 'Medium', p_incident_id => v_inc5);
  SELECT COUNT(*) INTO v_before FROM incident_guard;

  v_code := 0;
  BEGIN incident_ops_pkg.assign_team(v_inc5, 'TG04', 'ZZZ', v_equip);   -- Lead is fine, Backup does not exist
  EXCEPTION WHEN OTHERS THEN v_code := SQLCODE; END;
  report(36, 'assign_team with a bad Backup guard fails with the guard error', '-20006', TO_CHAR(v_code));

  SELECT COUNT(*) INTO v_after FROM incident_guard;
  report(37, 'INCIDENT_GUARD row count is unchanged (Lead insert was undone)', TO_CHAR(v_before), TO_CHAR(v_after));
  SELECT COUNT(*) INTO v_n FROM incident_equipment WHERE incident_id = v_inc5;
  report(38, 'no equipment row was left behind for that incident', '0', TO_CHAR(v_n));

  incident_ops_pkg.assign_team(v_inc5, 'TG04', 'TG03', v_equip);
  SELECT COUNT(*) INTO v_n  FROM incident_guard     WHERE incident_id = v_inc5;
  SELECT COUNT(*) INTO v_n2 FROM incident_equipment WHERE incident_id = v_inc5;
  report(39, 'assign_team with valid input: guards/equipment', '2/1', v_n || '/' || v_n2);

  v_text := incident_ops_pkg.incident_summary(v_inc5);
  report(40, 'incident_summary returns a line for the incident', 'OK', CASE WHEN v_text LIKE v_inc5 || ' | %' THEN 'OK' ELSE 'BAD' END);
  DBMS_OUTPUT.PUT_LINE('     summary: ' || v_text);

  DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
  DBMS_OUTPUT.PUT_LINE('TOTAL: ' || v_pass || ' passed, ' || v_fail || ' failed');
END;
/

-- Leave the database exactly as it was before the test.
ROLLBACK;
SELECT COUNT(*) AS test_guards_left FROM guard WHERE guard_id LIKE 'TG0%';
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
SPOOL OFF
