-- ============================================================
-- File    : trace/00_stop_trace.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Stop SQL Trace for this session
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE;
COLUMN trace_file FORMAT A150
SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';
