-- ============================================================
-- File    : trace/txn_a_dispatch_25_incidents.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Transaction A for SQL Trace: 25 incidents dispatched one by one with pkg_dispatch (many small statements)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET SERVEROUTPUT ON
-- TRANSACTION A: a typical control-room day, 25 separate dispatch calls. Each call finds a guard, inserts the incident
-- and the guards, and every data change also passes through the triggers and writes an audit row.
-- The rule only allows data changes at weekends, so the script pretends it is Saturday 2026-12-19 and rolls the
-- incidents back at the end (the audit rows stay: they are written by an autonomous transaction).
-- Run it between 00_start_trace.sql and 00_stop_trace.sql.
EXEC prc_set_simulated_date(DATE '2026-12-19');

DECLARE
  v_site  site.site_id%TYPE;
  v_type  incident_type.type_id%TYPE;
  v_src   alert_source.source_id%TYPE;
  v_id    incident.incident_id%TYPE;
  v_lead  guard.guard_id%TYPE;
BEGIN
  SELECT MIN(site_id)   INTO v_site FROM site;
  SELECT MIN(type_id)   INTO v_type FROM incident_type;
  SELECT MIN(source_id) INTO v_src  FROM alert_source;
  FOR i IN 1 .. 25 LOOP
    pkg_dispatch.dispatch_incident(v_site, v_type, v_src,
                                   CASE MOD(i, 2) WHEN 0 THEN 'Critical' ELSE 'Low' END,
                                   DATE '2031-01-01' + i, '10:00', v_id, v_lead);
  END LOOP;
  ROLLBACK;
END;
/
EXEC prc_clear_simulated_date;
