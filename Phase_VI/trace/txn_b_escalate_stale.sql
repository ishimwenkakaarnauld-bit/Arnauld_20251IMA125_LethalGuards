-- ============================================================
-- File    : trace/txn_b_escalate_stale.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Transaction B for SQL Trace: one bulk call that escalates all old incidents under review
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET SERVEROUTPUT ON
-- TRANSACTION B: one call to prc_escalate_stale_incidents, which handles all stale incidents with a single
-- explicit cursor, BULK COLLECT and FORALL. Same rule handling as transaction A (weekend date, rollback at the end).
-- Run it between 00_start_trace.sql and 00_stop_trace.sql.
EXEC prc_set_simulated_date(DATE '2026-12-19');

DECLARE
  v_rows  NUMBER;
BEGIN
  prc_escalate_stale_incidents(30, v_rows);
  DBMS_OUTPUT.PUT_LINE('Incidents escalated in this transaction: ' || v_rows);
  ROLLBACK;
END;
/
EXEC prc_clear_simulated_date;
