-- ============================================================
-- File    : plsql/00_setup_config.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Phase 5 setup - configuration table (no hard-coded business values) and incident id sequence
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SHOW USER
SHOW CON_NAME

-- Re-run helper: drops the Phase 5 support objects if they already exist.
BEGIN
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name = 'APP_CONFIG') LOOP
    EXECUTE IMMEDIATE 'DROP TABLE app_config PURGE';
  END LOOP;
  FOR s IN (SELECT sequence_name FROM user_sequences WHERE sequence_name = 'SEQ_INCIDENT_NO') LOOP
    EXECUTE IMMEDIATE 'DROP SEQUENCE seq_incident_no';
  END LOOP;
END;
/

-- Values that may change (response deadlines, cost rates, guard workload) live here, not in the code.
CREATE TABLE app_config (
  config_key    VARCHAR2(40)  CONSTRAINT nn_app_config_config_key   NOT NULL,
  config_value  NUMBER        CONSTRAINT nn_app_config_config_value NOT NULL,
  description   VARCHAR2(200),
  CONSTRAINT pk_app_config PRIMARY KEY (config_key) USING INDEX TABLESPACE lethalguards_idx
) TABLESPACE lethalguards_data;

INSERT INTO app_config VALUES ('MAX_OPEN_PER_GUARD',  2,      'Most open incidents (Under Review or Escalated) one guard may hold at the same time');
INSERT INTO app_config VALUES ('SLA_MIN_LOW',         120,    'Minutes allowed before a Low incident under review counts as overdue');
INSERT INTO app_config VALUES ('SLA_MIN_MEDIUM',      60,     'Minutes allowed before a Medium incident counts as overdue');
INSERT INTO app_config VALUES ('SLA_MIN_HIGH',        30,     'Minutes allowed before a High incident counts as overdue');
INSERT INTO app_config VALUES ('SLA_MIN_CRITICAL',    15,     'Minutes allowed before a Critical incident counts as overdue');
INSERT INTO app_config VALUES ('COST_BASE_LOW',       20000,  'Standard base cost in RWF of a Low incident');
INSERT INTO app_config VALUES ('COST_BASE_MEDIUM',    50000,  'Standard base cost in RWF of a Medium incident');
INSERT INTO app_config VALUES ('COST_BASE_HIGH',      100000, 'Standard base cost in RWF of a High incident');
INSERT INTO app_config VALUES ('COST_BASE_CRITICAL',  200000, 'Standard base cost in RWF of a Critical incident');
INSERT INTO app_config VALUES ('COST_PER_GUARD',      15000,  'Added cost in RWF for each guard assigned');
INSERT INTO app_config VALUES ('COST_PER_EQUIPMENT',  10000,  'Added cost in RWF for each equipment item used');
COMMIT;

-- New incidents get ids like N000001 (7 characters, fits VARCHAR2(10)); the N prefix keeps them apart from loaded data.
CREATE SEQUENCE seq_incident_no START WITH 1 INCREMENT BY 1 NOCACHE;

SELECT config_key, config_value FROM app_config ORDER BY config_key;
