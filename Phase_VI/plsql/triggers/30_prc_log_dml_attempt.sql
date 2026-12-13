-- ============================================================
-- File    : plsql/triggers/30_prc_log_dml_attempt.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Procedure (Task 4): write one audit-log row; the row is kept even if the user's change is cancelled
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- AUTONOMOUS TRANSACTION: it commits only the audit row. When a denied change is cancelled (exception) or the
-- user later runs ROLLBACK, the audit row is already saved. That is how a denied attempt stays in the log.
-- If the audit row cannot be written, the change is denied too (fail closed): no change without a record.
-- Parameters: all IN. Error codes: -20105 audit log unavailable.
CREATE OR REPLACE PROCEDURE prc_log_dml_attempt (
  p_table      IN dml_audit_log.table_name%TYPE,
  p_operation  IN dml_audit_log.operation%TYPE,
  p_result     IN dml_audit_log.result%TYPE,
  p_reason     IN dml_audit_log.reason%TYPE,
  p_rows       IN dml_audit_log.rows_affected%TYPE DEFAULT NULL)
IS
  PRAGMA AUTONOMOUS_TRANSACTION;
  v_code  NUMBER;
  v_msg   VARCHAR2(4000);
BEGIN
  INSERT INTO dml_audit_log (db_user, os_user, table_name, operation, result, reason, rows_affected)
  VALUES (SYS_CONTEXT('USERENV', 'SESSION_USER'), SYS_CONTEXT('USERENV', 'OS_USER'),
          p_table, p_operation, p_result, SUBSTR(p_reason, 1, 300), p_rows);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    v_code := SQLCODE;
    v_msg  := SQLERRM;
    ROLLBACK;
    prc_log_error('prc_log_dml_attempt', v_code, v_msg, p_table || ' ' || p_operation);
    RAISE_APPLICATION_ERROR(-20105, 'The audit log is not available, so the change was denied for safety.');
END prc_log_dml_attempt;
/
SHOW ERRORS
