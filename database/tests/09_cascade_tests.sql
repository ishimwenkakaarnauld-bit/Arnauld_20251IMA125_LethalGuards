-- ============================================================
-- File    : 09_cascade_tests.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 4 - demonstrate ON DELETE CASCADE, ON DELETE SET NULL, NO ACTION and key updates
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
SHOW USER
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

-- Every demonstration ends with ROLLBACK, so the data is restored.

PROMPT ---- 1. ON DELETE CASCADE: delete an incident, its guard and equipment rows go with it
DECLARE
  v_id incident.incident_id%TYPE;
  v_g1 NUMBER; v_e1 NUMBER; v_g2 NUMBER; v_e2 NUMBER; v_i2 NUMBER;
BEGIN
  SELECT MIN(incident_id) INTO v_id FROM incident_equipment;
  SELECT COUNT(*) INTO v_g1 FROM incident_guard     WHERE incident_id = v_id;
  SELECT COUNT(*) INTO v_e1 FROM incident_equipment WHERE incident_id = v_id;
  DBMS_OUTPUT.PUT_LINE('BEFORE: incident ' || v_id || ' has ' || v_g1 || ' guard rows and ' || v_e1 || ' equipment rows');
  DELETE FROM incident WHERE incident_id = v_id;
  SELECT COUNT(*) INTO v_i2 FROM incident           WHERE incident_id = v_id;
  SELECT COUNT(*) INTO v_g2 FROM incident_guard     WHERE incident_id = v_id;
  SELECT COUNT(*) INTO v_e2 FROM incident_equipment WHERE incident_id = v_id;
  DBMS_OUTPUT.PUT_LINE('AFTER : incident rows = ' || v_i2 || ', guard rows = ' || v_g2 || ', equipment rows = ' || v_e2 || '  (children deleted)');
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('Rolled back: data restored.');
END;
/

PROMPT ---- 2. ON DELETE SET NULL: delete an alert source, its incidents stay with source_id = NULL
DECLARE
  v_s NUMBER; v_n1 NUMBER; v_null1 NUMBER; v_n2 NUMBER; v_null2 NUMBER;
BEGIN
  SELECT source_id INTO v_s
  FROM  (SELECT source_id FROM incident WHERE source_id IS NOT NULL
         GROUP BY source_id ORDER BY COUNT(*) DESC)
  WHERE ROWNUM = 1;
  SELECT COUNT(*) INTO v_n1    FROM incident WHERE source_id = v_s;
  SELECT COUNT(*) INTO v_null1 FROM incident WHERE source_id IS NULL;
  DBMS_OUTPUT.PUT_LINE('BEFORE: source ' || v_s || ' is used by ' || v_n1 || ' incidents; incidents with NULL source = ' || v_null1);
  DELETE FROM alert_source WHERE source_id = v_s;
  SELECT COUNT(*) INTO v_n2    FROM incident WHERE source_id = v_s;
  SELECT COUNT(*) INTO v_null2 FROM incident WHERE source_id IS NULL;
  DBMS_OUTPUT.PUT_LINE('AFTER : incidents still pointing to it = ' || v_n2 || '; incidents with NULL source = ' || v_null2 || '  (no incident lost)');
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('Rolled back: data restored.');
END;
/

PROMPT ---- 3. NO ACTION: deleting a parent that still has children is rejected
BEGIN
  DELETE FROM client WHERE client_id = (SELECT MIN(client_id) FROM site);
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: client deleted'); ROLLBACK;
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('CLIENT with sites -> ' || SQLERRM); ROLLBACK;
END;
/
BEGIN
  DELETE FROM site WHERE site_id = (SELECT MIN(site_id) FROM incident);
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: site deleted'); ROLLBACK;
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('SITE with incidents -> ' || SQLERRM); ROLLBACK;
END;
/
BEGIN
  DELETE FROM guard WHERE guard_id = (SELECT MIN(guard_id) FROM incident_guard);
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: guard deleted'); ROLLBACK;
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('GUARD with incident history -> ' || SQLERRM); ROLLBACK;
END;
/
BEGIN
  DELETE FROM incident_type WHERE type_id = (SELECT MIN(type_id) FROM incident);
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: incident type deleted'); ROLLBACK;
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('INCIDENT_TYPE in use -> ' || SQLERRM); ROLLBACK;
END;
/

PROMPT ---- 4. Key update: ON UPDATE CASCADE does not exist in Oracle, changing a referenced key is rejected
BEGIN
  UPDATE incident SET incident_id = 'INC-9999'
  WHERE  incident_id = (SELECT MIN(incident_id) FROM incident_guard);
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: key changed'); ROLLBACK;
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('UPDATE of a referenced key -> ' || SQLERRM); ROLLBACK;
END;
/
