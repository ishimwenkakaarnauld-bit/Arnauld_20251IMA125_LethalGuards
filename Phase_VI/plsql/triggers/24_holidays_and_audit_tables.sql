-- ============================================================
-- File    : plsql/triggers/24_holidays_and_audit_tables.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : HOLIDAYS table, DML audit log table and sample public holidays
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SHOW USER
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

BEGIN
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name IN ('HOLIDAYS','DML_AUDIT_LOG')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
  FOR s IN (SELECT sequence_name FROM user_sequences WHERE sequence_name IN ('SEQ_HOLIDAY_ID','SEQ_DML_AUDIT_ID')) LOOP
    EXECUTE IMMEDIATE 'DROP SEQUENCE ' || s.sequence_name;
  END LOOP;
END;
/

CREATE SEQUENCE seq_holiday_id   START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_dml_audit_id START WITH 1 INCREMENT BY 1 NOCACHE;

-- ---------- Task 1a: the HOLIDAYS table ----------
CREATE TABLE holidays (
  holiday_id    NUMBER(6)     DEFAULT seq_holiday_id.NEXTVAL CONSTRAINT nn_holidays_holiday_id NOT NULL,
  holiday_date  DATE          CONSTRAINT nn_holidays_holiday_date NOT NULL,
  holiday_name  VARCHAR2(100) CONSTRAINT nn_holidays_holiday_name NOT NULL
) TABLESPACE lethalguards_data;
ALTER TABLE holidays ADD CONSTRAINT pk_holidays PRIMARY KEY (holiday_id) USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE holidays ADD CONSTRAINT uq_holidays_holiday_date UNIQUE (holiday_date) USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE holidays ADD CONSTRAINT ck_holidays_holiday_date CHECK (holiday_date = TRUNC(holiday_date));   -- date only, no time part

-- Sample data: Rwandan public holidays for the coming months. Check them against the official calendar and
-- add the movable ones (Easter, Eid, Umuganura...) when they are announced. Only the administrator maintains this table.
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-02', 'Day after New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-02-01', 'National Heroes'' Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-04-07', 'Genocide against the Tutsi Memorial Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-05-01', 'Labour Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-01', 'Independence Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-04', 'Liberation Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-08-15', 'Assumption Day');
COMMIT;

-- ---------- Task 1b: the audit log ----------
CREATE TABLE dml_audit_log (
  log_id         NUMBER(12)    DEFAULT seq_dml_audit_id.NEXTVAL CONSTRAINT nn_dml_audit_log_log_id NOT NULL,
  attempt_time   TIMESTAMP     DEFAULT SYSTIMESTAMP             CONSTRAINT nn_dml_audit_log_attempt_time NOT NULL,
  db_user        VARCHAR2(128) CONSTRAINT nn_dml_audit_log_db_user    NOT NULL,
  os_user        VARCHAR2(128),
  table_name     VARCHAR2(128) CONSTRAINT nn_dml_audit_log_table_name NOT NULL,
  operation      VARCHAR2(6)   CONSTRAINT nn_dml_audit_log_operation  NOT NULL,
  result         VARCHAR2(7)   CONSTRAINT nn_dml_audit_log_result     NOT NULL,
  reason         VARCHAR2(300),
  rows_affected  NUMBER(10)
) TABLESPACE lethalguards_data;
ALTER TABLE dml_audit_log ADD CONSTRAINT pk_dml_audit_log PRIMARY KEY (log_id) USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE dml_audit_log ADD CONSTRAINT ck_dml_audit_log_operation CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE'));
ALTER TABLE dml_audit_log ADD CONSTRAINT ck_dml_audit_log_result    CHECK (result IN ('ALLOWED', 'DENIED'));
CREATE INDEX idx_dml_audit_log_attempt_time ON dml_audit_log (attempt_time) TABLESPACE lethalguards_idx;

SELECT holiday_date, TO_CHAR(holiday_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') AS weekday, holiday_name FROM holidays ORDER BY holiday_date;
