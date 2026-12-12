-- ============================================================
-- File    : 08_constraint_tests.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 3 - prove each constraint type rejects bad data (with the Oracle error message)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
SHOW USER
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

-- Each block tries a statement that SHOULD be rejected and prints the Oracle error message.
-- Every block ends with ROLLBACK, so no test data stays in the tables.

PROMPT ---- PRIMARY KEY: duplicate incident_id -> expect ORA-00001 (pk_incident)
BEGIN
  INSERT INTO incident (incident_id, site_id, type_id, incident_date, incident_time, severity)
    SELECT incident_id, site_id, type_id, incident_date, incident_time, severity FROM incident WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: the statement was accepted');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('REJECTED AS EXPECTED: ' || SQLERRM);
  ROLLBACK;
END;
/

PROMPT ---- FOREIGN KEY: incident for a site that does not exist -> expect ORA-02291 (fk_incident_site)
BEGIN
  INSERT INTO incident (incident_id, site_id, type_id, incident_date, incident_time, severity)
    VALUES ('INC-TEST1', -999, (SELECT MIN(type_id) FROM incident_type), SYSDATE, '10:30', 'Low');
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: the statement was accepted');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('REJECTED AS EXPECTED: ' || SQLERRM);
  ROLLBACK;
END;
/

PROMPT ---- NOT NULL: client without a name -> expect ORA-01400 (nn_client_client_name)
BEGIN
  INSERT INTO client (client_name, client_sector) VALUES (NULL, 'Retail');
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: the statement was accepted');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('REJECTED AS EXPECTED: ' || SQLERRM);
  ROLLBACK;
END;
/

PROMPT ---- UNIQUE: second client with an existing name -> expect ORA-00001 (uq_client_client_name)
BEGIN
  INSERT INTO client (client_name, client_sector)
    SELECT client_name, client_sector FROM client WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: the statement was accepted');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('REJECTED AS EXPECTED: ' || SQLERRM);
  ROLLBACK;
END;
/

PROMPT ---- CHECK (list): severity 'Extreme' -> expect ORA-02290 (ck_incident_severity)
BEGIN
  INSERT INTO incident (incident_id, site_id, type_id, incident_date, incident_time, severity)
    VALUES ('INC-TEST2', (SELECT MIN(site_id) FROM site), (SELECT MIN(type_id) FROM incident_type), SYSDATE, '10:30', 'Extreme');
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: the statement was accepted');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('REJECTED AS EXPECTED: ' || SQLERRM);
  ROLLBACK;
END;
/

PROMPT ---- CHECK (value rule): negative response time on an UPDATE -> expect ORA-02290 (ck_incident_response_minutes)
BEGIN
  UPDATE incident SET response_minutes = -5 WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: the statement was accepted');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('REJECTED AS EXPECTED: ' || SQLERRM);
  ROLLBACK;
END;
/

PROMPT ---- CHECK (format): time '25:99' -> expect ORA-02290 (ck_incident_incident_time)
BEGIN
  INSERT INTO incident (incident_id, site_id, type_id, incident_date, incident_time, severity)
    VALUES ('INC-TEST3', (SELECT MIN(site_id) FROM site), (SELECT MIN(type_id) FROM incident_type), SYSDATE, '25:99', 'Low');
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: the statement was accepted');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('REJECTED AS EXPECTED: ' || SQLERRM);
  ROLLBACK;
END;
/

PROMPT ---- UNIQUE function-based index: a second Lead guard on one incident -> expect ORA-00001 (idx_incident_guard_lead)
BEGIN
  INSERT INTO incident_guard (incident_id, guard_id, guard_role)
    SELECT ig.incident_id, g.guard_id, 'Lead'
    FROM   incident_guard ig, guard g
    WHERE  ig.guard_role = 'Lead' AND g.guard_id <> ig.guard_id AND ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: the statement was accepted');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('REJECTED AS EXPECTED: ' || SQLERRM);
  ROLLBACK;
END;
/

PROMPT ---- PROTECTED VIEW: lowering severity through vw_serious_incidents -> expect ORA-01402 (WITH CHECK OPTION)
BEGIN
  UPDATE vw_serious_incidents SET severity = 'Low' WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('UNEXPECTED: the statement was accepted');
  ROLLBACK;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('REJECTED AS EXPECTED: ' || SQLERRM);
  ROLLBACK;
END;
/

PROMPT ---- DEFAULT: an insert that leaves out status and police_called gets the default values
DECLARE
  v_status incident.status%TYPE;
  v_police incident.police_called%TYPE;
BEGIN
  INSERT INTO incident (incident_id, site_id, type_id, incident_date, incident_time, severity)
  VALUES ('INC-TEST4', (SELECT MIN(site_id) FROM site), (SELECT MIN(type_id) FROM incident_type), SYSDATE, '09:15', 'Low');
  SELECT status, police_called INTO v_status, v_police FROM incident WHERE incident_id = 'INC-TEST4';
  DBMS_OUTPUT.PUT_LINE('DEFAULT applied: status = ' || v_status || ', police_called = ' || v_police);
  ROLLBACK;
END;
/

PROMPT ---- Status of all constraints (name, type, table, status, validated)
COLUMN constraint_name FORMAT A36
COLUMN table_name      FORMAT A20
SELECT constraint_name, constraint_type, table_name, status, validated
FROM   user_constraints
WHERE  table_name IN ('CLIENT','GUARD','INCIDENT_TYPE','ALERT_SOURCE','EQUIPMENT','SITE','INCIDENT',
                      'INCIDENT_GUARD','INCIDENT_EQUIPMENT')
ORDER  BY table_name, constraint_type, constraint_name;
