-- ============================================================
-- File    : plsql/packages/11_incident_ops_pkg_spec.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Package specification - the public face of incident operations (only what other users may call)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

CREATE OR REPLACE PACKAGE incident_ops_pkg AS
  -- Public constant: how many rows the bulk escalation handles per batch.
  c_default_batch_size CONSTANT PLS_INTEGER := 100;

  -- Assign a Lead guard, an optional Backup guard and optional equipment as ONE unit:
  -- if any step fails, every step is undone (SAVEPOINT) and the error is passed on. The caller commits.
  PROCEDURE assign_team (
    p_incident_id     IN incident.incident_id%TYPE,
    p_lead_guard_id   IN guard.guard_id%TYPE,
    p_backup_guard_id IN guard.guard_id%TYPE     DEFAULT NULL,
    p_equipment_id    IN equipment.equipment_id%TYPE DEFAULT NULL
  );

  -- Same job as escalate_overdue_incidents, but BULK COLLECT + FORALL for large volumes.
  PROCEDURE escalate_overdue_bulk (
    p_as_of           IN  DATE     DEFAULT SYSDATE,
    p_dry_run         IN  VARCHAR2 DEFAULT 'Y',
    p_escalated_count OUT PLS_INTEGER
  );

  -- One readable line describing an incident, for the control-room screen.
  FUNCTION incident_summary (
    p_incident_id IN incident.incident_id%TYPE
  ) RETURN VARCHAR2;
END incident_ops_pkg;
/
SHOW ERRORS
