-- ============================================================
-- File    : plsql/triggers/32_simple_triggers.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 3: simple statement-level triggers that enforce the rule on 8 tables, plus the append-only audit log trigger
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- SIMPLE TRIGGERS (Task 3): one statement-level BEFORE trigger per protected table. The rule only needs the
-- date and the kind of statement, not the individual rows, so a statement-level trigger is enough: it runs once
-- per statement, before any row is touched, and a denied statement stops at once with a clear message.
-- The incident table is the busiest and needs row counts, so it has the COMPOUND trigger (next script).

CREATE OR REPLACE TRIGGER trg_client_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON client
DECLARE
  v_operation  VARCHAR2(6);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_dml_rule('CLIENT', v_operation);
END trg_client_dml_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_site_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON site
DECLARE
  v_operation  VARCHAR2(6);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_dml_rule('SITE', v_operation);
END trg_site_dml_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_guard_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON guard
DECLARE
  v_operation  VARCHAR2(6);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_dml_rule('GUARD', v_operation);
END trg_guard_dml_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_incident_type_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON incident_type
DECLARE
  v_operation  VARCHAR2(6);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_dml_rule('INCIDENT_TYPE', v_operation);
END trg_incident_type_dml_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_alert_source_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON alert_source
DECLARE
  v_operation  VARCHAR2(6);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_dml_rule('ALERT_SOURCE', v_operation);
END trg_alert_source_dml_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_equipment_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON equipment
DECLARE
  v_operation  VARCHAR2(6);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_dml_rule('EQUIPMENT', v_operation);
END trg_equipment_dml_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_incident_guard_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON incident_guard
DECLARE
  v_operation  VARCHAR2(6);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_dml_rule('INCIDENT_GUARD', v_operation);
END trg_incident_guard_dml_rule;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_incident_equipment_dml_rule
BEFORE INSERT OR UPDATE OR DELETE ON incident_equipment
DECLARE
  v_operation  VARCHAR2(6);
BEGIN
  v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  prc_enforce_dml_rule('INCIDENT_EQUIPMENT', v_operation);
END trg_incident_equipment_dml_rule;
/
SHOW ERRORS

-- The audit log is append-only: nobody (not even the administrator) may change or delete a log row.
CREATE OR REPLACE TRIGGER trg_dml_audit_log_append_only
BEFORE UPDATE OR DELETE ON dml_audit_log
BEGIN
  RAISE_APPLICATION_ERROR(-20104, 'The audit log is append-only: rows cannot be changed or deleted.');
END trg_dml_audit_log_append_only;
/
SHOW ERRORS

SELECT trigger_name, table_name, trigger_type, triggering_event, status
FROM   user_triggers
ORDER  BY table_name;
