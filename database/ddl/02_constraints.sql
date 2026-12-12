-- ============================================================
-- File    : 02_constraints.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 3/4 - named PK, UQ, FK (with delete rules) and CHECK constraints, all ENABLED and VALIDATED
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SHOW USER

-- Naming: pk_<table>, fk_<child>_<parent>, uq_<table>_<column>, ck_<table>_<column>.
-- Constraint and index names longer than 30 characters need Oracle 12.2 or later (19c, 23ai are fine).
-- Primary key and unique indexes are stored in the index tablespace.

-- ---------- PRIMARY KEYS ----------
ALTER TABLE client             ADD CONSTRAINT pk_client             PRIMARY KEY (client_id)  USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE guard              ADD CONSTRAINT pk_guard              PRIMARY KEY (guard_id)   USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE incident_type      ADD CONSTRAINT pk_incident_type      PRIMARY KEY (type_id)    USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE alert_source       ADD CONSTRAINT pk_alert_source       PRIMARY KEY (source_id)  USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE equipment          ADD CONSTRAINT pk_equipment          PRIMARY KEY (equipment_id) USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE site               ADD CONSTRAINT pk_site               PRIMARY KEY (site_id)    USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE incident           ADD CONSTRAINT pk_incident           PRIMARY KEY (incident_id) USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE incident_guard     ADD CONSTRAINT pk_incident_guard     PRIMARY KEY (incident_id, guard_id)     USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE incident_equipment ADD CONSTRAINT pk_incident_equipment PRIMARY KEY (incident_id, equipment_id) USING INDEX TABLESPACE lethalguards_idx;

-- ---------- UNIQUE ----------
ALTER TABLE client        ADD CONSTRAINT uq_client_client_name       UNIQUE (client_name)    USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE site          ADD CONSTRAINT uq_site_site_name           UNIQUE (site_name)      USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE incident_type ADD CONSTRAINT uq_incident_type_type_name  UNIQUE (type_name)      USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE alert_source  ADD CONSTRAINT uq_alert_source_source_name UNIQUE (source_name)    USING INDEX TABLESPACE lethalguards_idx;
ALTER TABLE equipment     ADD CONSTRAINT uq_equipment_equipment_name UNIQUE (equipment_name) USING INDEX TABLESPACE lethalguards_idx;

-- ---------- FOREIGN KEYS (delete rule chosen for each) ----------
-- NO ACTION is Oracle's default: no clause is written, a delete with children is rejected.
ALTER TABLE site ADD CONSTRAINT fk_site_client
  FOREIGN KEY (client_id) REFERENCES client (client_id);                                   -- NO ACTION

ALTER TABLE incident ADD CONSTRAINT fk_incident_site
  FOREIGN KEY (site_id) REFERENCES site (site_id);                                         -- NO ACTION

ALTER TABLE incident ADD CONSTRAINT fk_incident_incident_type
  FOREIGN KEY (type_id) REFERENCES incident_type (type_id);                                -- NO ACTION

ALTER TABLE incident ADD CONSTRAINT fk_incident_alert_source
  FOREIGN KEY (source_id) REFERENCES alert_source (source_id) ON DELETE SET NULL;          -- SET NULL

ALTER TABLE incident_guard ADD CONSTRAINT fk_incident_guard_incident
  FOREIGN KEY (incident_id) REFERENCES incident (incident_id) ON DELETE CASCADE;           -- CASCADE

ALTER TABLE incident_guard ADD CONSTRAINT fk_incident_guard_guard
  FOREIGN KEY (guard_id) REFERENCES guard (guard_id);                                      -- NO ACTION

ALTER TABLE incident_equipment ADD CONSTRAINT fk_incident_equipment_incident
  FOREIGN KEY (incident_id) REFERENCES incident (incident_id) ON DELETE CASCADE;           -- CASCADE

ALTER TABLE incident_equipment ADD CONSTRAINT fk_incident_equipment_equipment
  FOREIGN KEY (equipment_id) REFERENCES equipment (equipment_id);                          -- NO ACTION

-- ---------- CHECK ----------
ALTER TABLE guard ADD CONSTRAINT ck_guard_guard_rank
  CHECK (guard_rank IN ('Guard', 'Senior Guard', 'Supervisor'));

ALTER TABLE incident ADD CONSTRAINT ck_incident_severity
  CHECK (severity IN ('Low', 'Medium', 'High', 'Critical'));

ALTER TABLE incident ADD CONSTRAINT ck_incident_status
  CHECK (status IN ('Resolved', 'Escalated', 'False Alarm', 'Under Review'));

ALTER TABLE incident ADD CONSTRAINT ck_incident_police_called
  CHECK (police_called IN ('Y', 'N'));

ALTER TABLE incident ADD CONSTRAINT ck_incident_incident_time
  CHECK (REGEXP_LIKE(incident_time, '^([01][0-9]|2[0-3]):[0-5][0-9]$'));

ALTER TABLE incident ADD CONSTRAINT ck_incident_incident_date
  CHECK (incident_date >= DATE '2020-01-01');

ALTER TABLE incident ADD CONSTRAINT ck_incident_response_minutes
  CHECK (response_minutes > 0);

ALTER TABLE incident ADD CONSTRAINT ck_incident_cost_rwf
  CHECK (cost_rwf >= 0);

ALTER TABLE incident_guard ADD CONSTRAINT ck_incident_guard_guard_role
  CHECK (guard_role IN ('Lead', 'Backup'));

-- ---------- Replace any system-generated NOT NULL names (SYS_C...) from identity columns ----------
DECLARE
  v_cond VARCHAR2(4000);
  v_col  VARCHAR2(128);
BEGIN
  FOR c IN (SELECT constraint_name, table_name, search_condition
            FROM   user_constraints
            WHERE  constraint_type = 'C' AND constraint_name LIKE 'SYS\_C%' ESCAPE '\')
  LOOP
    v_cond := c.search_condition;
    v_col  := REGEXP_SUBSTR(v_cond, '"([A-Z0-9_]+)" IS NOT NULL', 1, 1, NULL, 1);
    IF v_col IS NOT NULL THEN
      EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name || ' RENAME CONSTRAINT ' || c.constraint_name ||
                        ' TO nn_' || LOWER(c.table_name) || '_' || LOWER(v_col);
    END IF;
  END LOOP;
END;
/

-- Every constraint must be ENABLED and VALIDATED
SELECT constraint_name, constraint_type, table_name, status, validated
FROM   user_constraints
WHERE  table_name IN ('CLIENT','GUARD','INCIDENT_TYPE','ALERT_SOURCE','EQUIPMENT','SITE','INCIDENT',
                      'INCIDENT_GUARD','INCIDENT_EQUIPMENT')
ORDER  BY table_name, constraint_type, constraint_name;
