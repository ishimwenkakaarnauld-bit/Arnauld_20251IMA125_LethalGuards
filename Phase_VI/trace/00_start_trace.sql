-- ============================================================
-- File    : trace/00_start_trace.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Start SQL Trace for this session (give the trace file a recognisable name)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

-- Usage: edit the identifier (TXN_A or TXN_B), run this script, run the transaction script, then 00_stop_trace.sql.
SET ECHO ON
SET LINESIZE 200
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'LG_TXN_A';      -- change to LG_TXN_B for transaction B
EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);

-- Where the trace file will be written (copy this path, you need it for TKPROF):
COLUMN trace_file FORMAT A150
SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';
