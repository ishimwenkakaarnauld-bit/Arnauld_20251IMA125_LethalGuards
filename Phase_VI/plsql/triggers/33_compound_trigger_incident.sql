-- ============================================================
-- File    : plsql/triggers/33_compound_trigger_incident.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 3: the compound trigger on INCIDENT (rule check before, row count and audit after)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- WHY A COMPOUND TRIGGER ON INCIDENT: one trigger body, four timing points that SHARE variables.
--   BEFORE STATEMENT : check the rule; a denied statement is logged and stopped before any row is touched.
--   AFTER EACH ROW   : count the rows changed (no query on INCIDENT, so there is no mutating-table error).
--   AFTER STATEMENT  : write ONE audit row with the final number of rows for an allowed statement.
-- With simple triggers, the row-level part cannot hand its count to the statement-level part (they do not share
-- variables), so I would have to log once per row (thousands of audit rows for one bulk update) or use a package
-- variable that is easy to leave dirty between statements. The compound trigger keeps that state in one place.
CREATE OR REPLACE TRIGGER trg_incident_dml_rule
FOR INSERT OR UPDATE OR DELETE ON incident
COMPOUND TRIGGER

  v_operation  VARCHAR2(6);
  v_rows       PLS_INTEGER := 0;

  BEFORE STATEMENT IS
  BEGIN
    v_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    v_rows      := 0;
    prc_enforce_dml_rule('INCIDENT', v_operation, FALSE);   -- logs and raises when DENIED; stays silent when allowed
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    v_rows := v_rows + 1;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    prc_log_dml_attempt('INCIDENT', v_operation, 'ALLOWED', 'Weekend and not a public holiday', v_rows);
  END AFTER STATEMENT;

END trg_incident_dml_rule;
/
SHOW ERRORS
