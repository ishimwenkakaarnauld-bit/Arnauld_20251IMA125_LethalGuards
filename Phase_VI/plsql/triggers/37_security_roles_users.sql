-- ============================================================
-- File    : plsql/triggers/37_security_roles_users.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 6: security - profile, roles, least-privilege users and who can do what
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SHOW USER
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

-- SECURITY APPROACH (details in docs/phase6_report):
--  1. Least privilege: three roles; nobody except the administrator can change a table directly.
--  2. All writing goes through definer-rights procedures (they run with the owner's rights, the caller needs only EXECUTE).
--  3. The weekday/holiday rule (triggers) applies to EVERYONE, including the owner, and cannot be skipped by a user.
--  4. The audit log is append-only and readable only by the auditor role.
--  5. SQL injection: bind variables, whitelists and DBMS_ASSERT (see 35_prc_search_incidents.sql).
--  6. A profile limits failed logins, idle time and password age.
-- The passwords below are for the LAB only. In a real system use strong secrets that are not stored in the code.

-- Re-run helper
BEGIN
  FOR u IN (SELECT username FROM dba_users WHERE username IN ('LG_OPERATOR', 'LG_AUDITOR', 'LG_VIEWER')) LOOP
    EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
  END LOOP;
  FOR r IN (SELECT role FROM dba_roles WHERE role IN ('LG_OPERATOR_ROLE', 'LG_AUDITOR_ROLE', 'LG_VIEWER_ROLE')) LOOP
    EXECUTE IMMEDIATE 'DROP ROLE ' || r.role;
  END LOOP;
  FOR p IN (SELECT DISTINCT profile FROM dba_profiles WHERE profile = 'LG_PROFILE') LOOP
    EXECUTE IMMEDIATE 'DROP PROFILE lg_profile CASCADE';
  END LOOP;
END;
/

CREATE PROFILE lg_profile LIMIT
  FAILED_LOGIN_ATTEMPTS 5
  PASSWORD_LOCK_TIME    1/24
  PASSWORD_LIFE_TIME    90
  SESSIONS_PER_USER     3
  IDLE_TIME             30;

CREATE ROLE lg_viewer_role;
CREATE ROLE lg_auditor_role;
CREATE ROLE lg_operator_role;

-- VIEWER: read-only reports, nothing else
GRANT SELECT ON vw_incident_report          TO lg_viewer_role;
GRANT SELECT ON vw_monthly_client_summary   TO lg_viewer_role;

-- AUDITOR: read the audit trail and the reports, change nothing
GRANT SELECT ON dml_audit_log               TO lg_auditor_role;
GRANT SELECT ON error_log                   TO lg_auditor_role;
GRANT SELECT ON holidays                    TO lg_auditor_role;
GRANT SELECT ON vw_upcoming_holidays        TO lg_auditor_role;
GRANT SELECT ON vw_incident_report          TO lg_auditor_role;

-- OPERATOR (control room): read reference data, change data ONLY through the procedures (EXECUTE, no table DML)
GRANT SELECT ON client                      TO lg_operator_role;
GRANT SELECT ON site                        TO lg_operator_role;
GRANT SELECT ON guard                       TO lg_operator_role;
GRANT SELECT ON incident_type               TO lg_operator_role;
GRANT SELECT ON alert_source                TO lg_operator_role;
GRANT SELECT ON equipment                   TO lg_operator_role;
GRANT SELECT ON vw_incident_report          TO lg_operator_role;
GRANT EXECUTE ON prc_register_incident      TO lg_operator_role;
GRANT EXECUTE ON prc_assign_backup_guard    TO lg_operator_role;
GRANT EXECUTE ON prc_reassign_lead_guard    TO lg_operator_role;
GRANT EXECUTE ON prc_close_incident         TO lg_operator_role;
GRANT EXECUTE ON pkg_dispatch               TO lg_operator_role;
GRANT EXECUTE ON prc_search_incidents       TO lg_operator_role;
-- Not granted to anyone but the administrator: prc_escalate_stale_incidents, prc_set_simulated_date,
-- prc_clear_simulated_date, prc_log_dml_attempt, prc_enforce_dml_rule, UPDATE/DELETE on any table.

CREATE USER lg_operator IDENTIFIED BY "Lg#Operator26" DEFAULT TABLESPACE lethalguards_data QUOTA 0 ON lethalguards_data PROFILE lg_profile;
CREATE USER lg_auditor  IDENTIFIED BY "Lg#Auditor26"  DEFAULT TABLESPACE lethalguards_data QUOTA 0 ON lethalguards_data PROFILE lg_profile;
CREATE USER lg_viewer   IDENTIFIED BY "Lg#Viewer26"   DEFAULT TABLESPACE lethalguards_data QUOTA 0 ON lethalguards_data PROFILE lg_profile;

GRANT CREATE SESSION, lg_operator_role TO lg_operator;
GRANT CREATE SESSION, lg_auditor_role  TO lg_auditor;
GRANT CREATE SESSION, lg_viewer_role   TO lg_viewer;

-- Who can do what
COLUMN grantee    FORMAT A18
COLUMN privilege  FORMAT A20
COLUMN table_name FORMAT A30
SELECT grantee, privilege, table_name
FROM   dba_tab_privs
WHERE  grantee IN ('LG_OPERATOR_ROLE', 'LG_AUDITOR_ROLE', 'LG_VIEWER_ROLE')
ORDER  BY grantee, table_name;

SELECT username, profile, account_status FROM dba_users WHERE username LIKE 'LG\_%' ESCAPE '\' ORDER BY username;
