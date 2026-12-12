-- ============================================================
-- File    : 01_create_tables.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 3 - create the 9 tables (parents first) in the lethalguards_data tablespace
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SHOW USER
SHOW CON_NAME

-- Re-run helper: drops the 9 tables if they already exist (nothing happens the first time).
BEGIN
  FOR t IN (SELECT table_name FROM user_tables
            WHERE  table_name IN ('INCIDENT_EQUIPMENT','INCIDENT_GUARD','INCIDENT','EQUIPMENT',
                                  'ALERT_SOURCE','INCIDENT_TYPE','GUARD','SITE','CLIENT'))
  LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/

-- NOT NULL constraints are named nn_<table>_<column>. Primary key, foreign key, unique and
-- check constraints are added with their own names in 02_constraints.sql.
-- Identity columns are implicitly NOT NULL; their names are fixed at the end of 02_constraints.sql.

-- ---------- PARENT TABLES ----------
CREATE TABLE client (
  client_id      NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  client_name    VARCHAR2(100) CONSTRAINT nn_client_client_name   NOT NULL,
  client_sector  VARCHAR2(50)  CONSTRAINT nn_client_client_sector NOT NULL
) TABLESPACE lethalguards_data;

CREATE TABLE guard (
  guard_id    VARCHAR2(10) CONSTRAINT nn_guard_guard_id   NOT NULL,
  guard_rank  VARCHAR2(20) CONSTRAINT nn_guard_guard_rank NOT NULL
) TABLESPACE lethalguards_data;

CREATE TABLE incident_type (
  type_id    NUMBER(5) GENERATED ALWAYS AS IDENTITY,
  type_name  VARCHAR2(50) CONSTRAINT nn_incident_type_type_name NOT NULL
) TABLESPACE lethalguards_data;

CREATE TABLE alert_source (
  source_id    NUMBER(5) GENERATED ALWAYS AS IDENTITY,
  source_name  VARCHAR2(50) CONSTRAINT nn_alert_source_source_name NOT NULL
) TABLESPACE lethalguards_data;

CREATE TABLE equipment (
  equipment_id    NUMBER(5) GENERATED ALWAYS AS IDENTITY,
  equipment_name  VARCHAR2(50) CONSTRAINT nn_equipment_equipment_name NOT NULL
) TABLESPACE lethalguards_data;

-- ---------- CHILD TABLES ----------
CREATE TABLE site (
  site_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  client_id  NUMBER(10)    CONSTRAINT nn_site_client_id NOT NULL,
  site_name  VARCHAR2(150) CONSTRAINT nn_site_site_name NOT NULL,
  district   VARCHAR2(50)  CONSTRAINT nn_site_district  NOT NULL
) TABLESPACE lethalguards_data;

CREATE TABLE incident (
  incident_id       VARCHAR2(10) CONSTRAINT nn_incident_incident_id NOT NULL,
  site_id           NUMBER(10)   CONSTRAINT nn_incident_site_id     NOT NULL,
  type_id           NUMBER(5)    CONSTRAINT nn_incident_type_id     NOT NULL,
  source_id         NUMBER(5),
  incident_date     DATE         CONSTRAINT nn_incident_incident_date NOT NULL,
  incident_time     VARCHAR2(5)  CONSTRAINT nn_incident_incident_time NOT NULL,
  severity          VARCHAR2(10) CONSTRAINT nn_incident_severity      NOT NULL,
  status            VARCHAR2(15) DEFAULT 'Under Review' CONSTRAINT nn_incident_status        NOT NULL,
  police_called     CHAR(1)      DEFAULT 'N'            CONSTRAINT nn_incident_police_called NOT NULL,
  response_minutes  NUMBER(4),
  cost_rwf          NUMBER(12)
) TABLESPACE lethalguards_data;

CREATE TABLE incident_guard (
  incident_id  VARCHAR2(10) CONSTRAINT nn_incident_guard_incident_id NOT NULL,
  guard_id     VARCHAR2(10) CONSTRAINT nn_incident_guard_guard_id    NOT NULL,
  guard_role   VARCHAR2(10) DEFAULT 'Backup' CONSTRAINT nn_incident_guard_guard_role NOT NULL
) TABLESPACE lethalguards_data;

CREATE TABLE incident_equipment (
  incident_id   VARCHAR2(10) CONSTRAINT nn_incident_equipment_incident_id  NOT NULL,
  equipment_id  NUMBER(5)    CONSTRAINT nn_incident_equipment_equipment_id NOT NULL
) TABLESPACE lethalguards_data;

SELECT table_name, tablespace_name FROM user_tables ORDER BY table_name;
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
