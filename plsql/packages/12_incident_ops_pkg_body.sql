-- ============================================================
-- File    : plsql/packages/12_incident_ops_pkg_body.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Package body - implementation plus private helpers (log_step, count_team) hidden from other users
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

CREATE OR REPLACE PACKAGE BODY incident_ops_pkg AS

  -- ---------- PRIVATE (not in the specification, so nobody outside can call them) ----------
  PROCEDURE log_step (p_message IN VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('[incident_ops_pkg] ' || p_message);
  END log_step;

  FUNCTION count_team (p_incident_id IN incident.incident_id%TYPE) RETURN PLS_INTEGER IS
    v_guards PLS_INTEGER;
  BEGIN
    SELECT COUNT(*) INTO v_guards FROM incident_guard WHERE incident_id = p_incident_id;
    RETURN v_guards;
  END count_team;

  -- ---------- PUBLIC ----------
  PROCEDURE assign_team (
    p_incident_id     IN incident.incident_id%TYPE,
    p_lead_guard_id   IN guard.guard_id%TYPE,
    p_backup_guard_id IN guard.guard_id%TYPE         DEFAULT NULL,
    p_equipment_id    IN equipment.equipment_id%TYPE DEFAULT NULL
  )
  IS
  BEGIN
    SAVEPOINT sp_assign_team;

    assign_guard(p_incident_id => p_incident_id, p_guard_id => p_lead_guard_id, p_guard_role => 'Lead');

    IF p_backup_guard_id IS NOT NULL THEN
      assign_guard(p_incident_id => p_incident_id, p_guard_id => p_backup_guard_id, p_guard_role => 'Backup');
    END IF;

    IF p_equipment_id IS NOT NULL THEN
      assign_equipment(p_incident_id => p_incident_id, p_equipment_id => p_equipment_id);
    END IF;

    log_step('Team assigned to ' || p_incident_id || ' (' || count_team(p_incident_id) || ' guards).');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK TO SAVEPOINT sp_assign_team;   -- undo every step of this call, nothing else
      log_step('assign_team undone for ' || p_incident_id || ': ' || SQLERRM);
      RAISE;
  END assign_team;

  PROCEDURE escalate_overdue_bulk (
    p_as_of           IN  DATE     DEFAULT SYSDATE,
    p_dry_run         IN  VARCHAR2 DEFAULT 'Y',
    p_escalated_count OUT PLS_INTEGER
  )
  IS
    TYPE t_id_tab IS TABLE OF incident.incident_id%TYPE;
    v_ids t_id_tab;

    -- One set-based query: the deadline comes from a JOIN to APP_CONFIG, not one function call per row.
    CURSOR c_overdue IS
      SELECT i.incident_id
      FROM   incident i
      JOIN   app_config cfg ON cfg.config_key = 'SLA_MIN_' || UPPER(i.severity)
      WHERE  i.status = 'Under Review'
      AND    (p_as_of - TO_DATE(TO_CHAR(i.incident_date, 'YYYY-MM-DD') || ' ' || i.incident_time,
                                'YYYY-MM-DD HH24:MI')) * 24 * 60 > cfg.config_value;
  BEGIN
    IF p_dry_run NOT IN ('Y', 'N') THEN
      RAISE_APPLICATION_ERROR(-20020, 'p_dry_run must be Y or N.');
    END IF;

    p_escalated_count := 0;

    OPEN c_overdue;
    LOOP
      FETCH c_overdue BULK COLLECT INTO v_ids LIMIT c_default_batch_size;
      EXIT WHEN v_ids.COUNT = 0;

      IF p_dry_run = 'N' THEN
        FORALL i IN 1 .. v_ids.COUNT
          UPDATE incident
          SET    status = 'Escalated'
          WHERE  incident_id = v_ids(i)
          AND    status = 'Under Review';
      END IF;

      p_escalated_count := p_escalated_count + v_ids.COUNT;
    END LOOP;
    CLOSE c_overdue;
  EXCEPTION
    WHEN OTHERS THEN
      IF c_overdue%ISOPEN THEN
        CLOSE c_overdue;
      END IF;
      RAISE;
  END escalate_overdue_bulk;

  FUNCTION incident_summary (
    p_incident_id IN incident.incident_id%TYPE
  ) RETURN VARCHAR2
  IS
    v_text VARCHAR2(500);
  BEGIN
    SELECT i.incident_id || ' | ' || s.site_name || ' | ' || i.severity || ' | ' || i.status
      INTO v_text
    FROM   incident i
    JOIN   site s ON s.site_id = i.site_id
    WHERE  i.incident_id = p_incident_id;

    RETURN v_text || ' | guards: ' || count_team(p_incident_id);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20004, 'Incident "' || p_incident_id || '" does not exist.');
  END incident_summary;

END incident_ops_pkg;
/
SHOW ERRORS
