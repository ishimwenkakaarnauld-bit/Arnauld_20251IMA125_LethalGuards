-- ============================================================
-- File    : tests/26_test_sql_injection.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Tests: SQL injection attempts against the safe search procedure (and the same attack on a deliberately unsafe demo)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
SHOW USER

-- DEMONSTRATION ONLY: a deliberately UNSAFE version that joins the user's text into the SQL.
-- It exists only to show the attack working, and it is dropped at the end of this script.
CREATE OR REPLACE PROCEDURE prc_search_incidents_unsafe (
  p_site_text  IN  VARCHAR2,
  o_result     OUT SYS_REFCURSOR)
IS
BEGIN
  OPEN o_result FOR
    'SELECT i.incident_id, i.incident_date, i.severity, s.site_name FROM incident i JOIN site s ON s.site_id = i.site_id '
    || 'WHERE s.site_name = ''' || p_site_text || '''';        -- NEVER do this: the text becomes part of the SQL
END prc_search_incidents_unsafe;
/
SHOW ERRORS

DECLARE
  v_actual     VARCHAR2(200);
  v_msg        VARCHAR2(4000);
  v_cur        SYS_REFCURSOR;
  v_id         incident.incident_id%TYPE;
  v_date       incident.incident_date%TYPE;
  v_sev        incident.severity%TYPE;
  v_site_name  site.site_name%TYPE;
  v_n          NUMBER;
  v_fragment   VARCHAR2(30);
BEGIN
  SELECT SUBSTR(MIN(site_name), 1, 8) INTO v_fragment FROM site;

  -- NORMAL | a normal search text finds incidents
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      prc_search_incidents(v_fragment, 'INCIDENT_DATE', v_cur);
      v_n := 0;
      LOOP
        FETCH v_cur INTO v_id, v_date, v_sev, v_site_name;
        EXIT WHEN v_cur%NOTFOUND;
        v_n := v_n + 1;
      END LOOP;
      CLOSE v_cur;
      v_actual := CASE WHEN v_n > 0 THEN 'FOUND' ELSE 'NONE' END;
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('prc_search_incidents', 'NORMAL', 'a normal search text finds incidents', 'FOUND', v_actual);

  -- INVALID | injection in the text ( x'' OR ''1''=''1 ) returns 0 rows: it is treated as plain text
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      prc_search_incidents('x'' OR ''1''=''1', 'INCIDENT_DATE', v_cur);
      v_n := 0;
      LOOP
        FETCH v_cur INTO v_id, v_date, v_sev, v_site_name;
        EXIT WHEN v_cur%NOTFOUND;
        v_n := v_n + 1;
      END LOOP;
      CLOSE v_cur;
      v_actual := TO_CHAR(v_n);
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('prc_search_incidents', 'INVALID', 'injection in the text ( x'' OR ''1''=''1 ) returns 0 rows: it is treated as plain text', '0', v_actual);

  -- INVALID | injection that tries to add a UNION query returns 0 rows
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      prc_search_incidents('zzz'' UNION SELECT table_name, SYSDATE, NULL, NULL FROM user_tables --', 'INCIDENT_DATE', v_cur);
      v_n := 0;
      LOOP
        FETCH v_cur INTO v_id, v_date, v_sev, v_site_name;
        EXIT WHEN v_cur%NOTFOUND;
        v_n := v_n + 1;
      END LOOP;
      CLOSE v_cur;
      v_actual := TO_CHAR(v_n);
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('prc_search_incidents', 'INVALID', 'injection that tries to add a UNION query returns 0 rows', '0', v_actual);

  -- INVALID | injection in the sort column is rejected with -20006
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      prc_search_incidents(v_fragment, 'incident_date; DROP TABLE client', v_cur);
      v_actual := 'NO ERROR';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('prc_search_incidents', 'INVALID', 'injection in the sort column is rejected with -20006', 'ERR-20006', v_actual);

  -- INVALID | sort column used to read another table is rejected with -20006
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      prc_search_incidents(v_fragment, '(SELECT 1 FROM dual)', v_cur);
      v_actual := 'NO ERROR';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('prc_search_incidents', 'INVALID', 'sort column used to read another table is rejected with -20006', 'ERR-20006', v_actual);

  -- INVALID | the CLIENT table still exists after the attacks
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      SELECT TO_CHAR(COUNT(*)) INTO v_actual FROM user_tables WHERE table_name = 'CLIENT';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('prc_search_incidents', 'INVALID', 'the CLIENT table still exists after the attacks', '1', v_actual);

  -- EDGE | wildcards typed by the user are treated as text (a single % finds nothing)
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      prc_search_incidents('%', 'INCIDENT_DATE', v_cur);
      v_n := 0;
      LOOP
        FETCH v_cur INTO v_id, v_date, v_sev, v_site_name;
        EXIT WHEN v_cur%NOTFOUND;
        v_n := v_n + 1;
      END LOOP;
      CLOSE v_cur;
      v_actual := TO_CHAR(v_n);
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('prc_search_incidents', 'EDGE', 'wildcards typed by the user are treated as text (a single % finds nothing)', '0', v_actual);

  -- INVALID | search text longer than 100 characters is rejected
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      prc_search_incidents(RPAD('a', 150, 'a'), 'INCIDENT_DATE', v_cur);
      v_actual := 'NO ERROR';
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('prc_search_incidents', 'INVALID', 'search text longer than 100 characters is rejected', 'ERR-20006', v_actual);

  -- INVALID | SAME attack on the UNSAFE demo returns rows: this is what the safe version prevents
  v_actual := NULL;  v_msg := NULL;
  BEGIN
      prc_search_incidents_unsafe('x'' OR ''1''=''1', v_cur);
      v_n := 0;
      LOOP
        FETCH v_cur INTO v_id, v_date, v_sev, v_site_name;
        EXIT WHEN v_cur%NOTFOUND;
        v_n := v_n + 1;
      END LOOP;
      CLOSE v_cur;
      v_actual := CASE WHEN v_n > 0 THEN 'VULNERABLE' ELSE 'SAFE' END;
  EXCEPTION WHEN OTHERS THEN v_actual := 'ERR' || SQLCODE; v_msg := SQLERRM;
  END;
  ROLLBACK;
  prc_log_test('prc_search_incidents_unsafe (demo)', 'INVALID', 'SAME attack on the UNSAFE demo returns rows: this is what the safe version prevents', 'VULNERABLE', v_actual);

  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('Injection tests finished. Run tests/22_test_report.sql to see the results.');
END;
/
DROP PROCEDURE prc_search_incidents_unsafe;
