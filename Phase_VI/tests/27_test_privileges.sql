-- ============================================================
-- File    : tests/27_test_privileges.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Tests: users without the required privileges are blocked (connects as each user)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET SERVEROUTPUT ON
-- Run as arnauld_admin first. Change the service if your host or port is different.
DEFINE svc = "localhost:1521/fri_20251ima125_arnauld_lg_db"
COLUMN pdb_name   FORMAT A32
COLUMN db_user    FORMAT A14

PROMPT ======== A. VIEWER (read-only reports) ========
CONNECT lg_viewer/"Lg#Viewer26"@&svc
SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
PROMPT -- viewer reads the report view (allowed): expect a number
SELECT COUNT(*) AS rows_in_report FROM arnauld_admin.vw_incident_report;
PROMPT -- viewer tries to INSERT into a table: expect ORA-00942 or ORA-01031
INSERT INTO arnauld_admin.client (client_name, client_sector) VALUES ('HACK', 'Test');
PROMPT -- viewer tries to read the audit log: expect ORA-00942
SELECT COUNT(*) FROM arnauld_admin.dml_audit_log;
PROMPT -- viewer tries to call a procedure: expect PLS-00201 or ORA-06550
BEGIN arnauld_admin.prc_close_incident('INC-0001', 'Resolved', 5, NULL); END;
/

PROMPT ======== B. OPERATOR (changes data only through procedures) ========
CONNECT lg_operator/"Lg#Operator26"@&svc
SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
PROMPT -- operator tries a direct DELETE on a table: expect ORA-01031 insufficient privileges
DELETE FROM arnauld_admin.incident WHERE incident_id = 'INC-0001';
PROMPT -- operator tries a direct UPDATE: expect ORA-01031
UPDATE arnauld_admin.client SET client_sector = 'X';
PROMPT -- operator tries to read the audit log: expect ORA-00942
SELECT COUNT(*) FROM arnauld_admin.dml_audit_log;
PROMPT -- operator tries to switch the rule test date (administrator only): expect PLS-00201 or ORA-06550
EXEC arnauld_admin.prc_set_simulated_date(DATE '2026-12-19');

PROMPT ======== C. OPERATOR meets the weekday rule (administrator pretends it is a Monday) ========
CONNECT arnauld_admin/Arnauld@&svc
EXEC prc_set_simulated_date(DATE '2026-12-14');
CONNECT lg_operator/"Lg#Operator26"@&svc
PROMPT -- the operator HAS the privilege, but the rule still denies the change: expect ORA-20101
DECLARE v_id incident.incident_id%TYPE;
BEGIN
  arnauld_admin.prc_register_incident((SELECT MIN(site_id) FROM arnauld_admin.site), (SELECT MIN(type_id) FROM arnauld_admin.incident_type),
                                      NULL, 'Low', DATE '2030-10-01', '10:00', (SELECT MIN(guard_id) FROM arnauld_admin.guard), v_id);
END;
/

PROMPT ======== D. AUDITOR (reads the audit trail) ========
CONNECT lg_auditor/"Lg#Auditor26"@&svc
SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS db_user, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
PROMPT -- the auditor sees the denied attempt of the operator (db_user = LG_OPERATOR)
SELECT attempt_time, db_user, table_name, operation, result FROM arnauld_admin.dml_audit_log
WHERE  db_user = 'LG_OPERATOR' ORDER BY log_id DESC FETCH FIRST 5 ROWS ONLY;
PROMPT -- the auditor tries to change the log: expect ORA-01031
DELETE FROM arnauld_admin.dml_audit_log;

PROMPT ======== Clean up: administrator clears the test date ========
CONNECT arnauld_admin/Arnauld@&svc
EXEC prc_clear_simulated_date;
