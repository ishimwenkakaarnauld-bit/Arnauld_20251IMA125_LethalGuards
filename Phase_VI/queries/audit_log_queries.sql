-- ============================================================
-- File    : queries/audit_log_queries.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Audit log queries: who tried what, and was it allowed?
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 250
SET PAGESIZE 100
COLUMN db_user    FORMAT A14
COLUMN table_name FORMAT A20
COLUMN reason     FORMAT A70 TRUNC
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT ---- Q1 The 20 most recent attempts (allowed and denied)
SELECT log_id, TO_CHAR(attempt_time, 'YYYY-MM-DD HH24:MI:SS') AS attempt_time, db_user, table_name, operation, result, rows_affected
FROM   dml_audit_log
ORDER  BY log_id DESC
FETCH FIRST 20 ROWS ONLY;

PROMPT ---- Q2 Every DENIED attempt with the reason the user was shown
SELECT TO_CHAR(attempt_time, 'YYYY-MM-DD HH24:MI:SS') AS attempt_time, db_user, table_name, operation, reason
FROM   dml_audit_log
WHERE  result = 'DENIED'
ORDER  BY log_id DESC;

PROMPT ---- Q3 Attempts per user and result
SELECT db_user, result, COUNT(*) AS attempts
FROM   dml_audit_log
GROUP  BY db_user, result
ORDER  BY db_user, result;

PROMPT ---- Q4 Attempts per table and operation
SELECT table_name, operation, result, COUNT(*) AS attempts
FROM   dml_audit_log
GROUP  BY table_name, operation, result
ORDER  BY table_name, operation, result;

PROMPT ---- Q5 Denied attempts per day (window function: running total)
SELECT TRUNC(attempt_time) AS day, COUNT(*) AS denied_today,
       SUM(COUNT(*)) OVER (ORDER BY TRUNC(attempt_time)) AS running_total
FROM   dml_audit_log
WHERE  result = 'DENIED'
GROUP  BY TRUNC(attempt_time)
ORDER  BY day;

PROMPT ---- Q6 Why attempts were denied (weekday versus holiday)
SELECT CASE WHEN reason LIKE '%public holiday%' THEN 'HOLIDAY'
            WHEN reason LIKE '%weekdays%'       THEN 'WEEKDAY'
            ELSE 'OTHER' END AS denied_because,
       COUNT(*) AS attempts
FROM   dml_audit_log
WHERE  result = 'DENIED'
GROUP  BY CASE WHEN reason LIKE '%public holiday%' THEN 'HOLIDAY'
               WHEN reason LIKE '%weekdays%'       THEN 'WEEKDAY'
               ELSE 'OTHER' END;

PROMPT ---- Q7 Allowed changes with the number of rows they changed (INCIDENT)
SELECT TO_CHAR(attempt_time, 'YYYY-MM-DD HH24:MI:SS') AS attempt_time, db_user, operation, rows_affected
FROM   dml_audit_log
WHERE  result = 'ALLOWED' AND table_name = 'INCIDENT' AND rows_affected IS NOT NULL
ORDER  BY log_id DESC
FETCH FIRST 20 ROWS ONLY;

PROMPT ---- Q8 Upcoming holidays (the days that will be blocked)
SELECT * FROM vw_upcoming_holidays ORDER BY holiday_date;
