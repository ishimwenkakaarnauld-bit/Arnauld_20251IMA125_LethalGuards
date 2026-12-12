-- ============================================================
-- File    : 03_indexes.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 5 - index every foreign key and the columns used in WHERE / JOIN / ORDER BY
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SHOW USER

-- All indexes are stored in the index tablespace and named idx_<table>_<column>.
-- Primary key and unique constraints already have their own indexes (see 02_constraints.sql).

-- ---------- Foreign key columns ----------
-- Why: Oracle does not index foreign keys. Without these, joins are slower and a delete on the
-- parent (especially ON DELETE CASCADE) scans and locks the whole child table.
CREATE INDEX idx_site_client_id ON site (client_id) TABLESPACE lethalguards_idx;                 -- joins SITE to CLIENT

-- COMPOSITE index: also serves the foreign key site_id (it is the leading column) and the common
-- question "incidents at a site in a date range".
CREATE INDEX idx_incident_site_date ON incident (site_id, incident_date) TABLESPACE lethalguards_idx;

CREATE INDEX idx_incident_type_id   ON incident (type_id)   TABLESPACE lethalguards_idx;         -- FK to INCIDENT_TYPE
CREATE INDEX idx_incident_source_id ON incident (source_id) TABLESPACE lethalguards_idx;         -- FK to ALERT_SOURCE (SET NULL scan)
CREATE INDEX idx_incident_guard_guard_id         ON incident_guard (guard_id)         TABLESPACE lethalguards_idx;  -- FK to GUARD
CREATE INDEX idx_incident_equipment_equipment_id ON incident_equipment (equipment_id) TABLESPACE lethalguards_idx;  -- FK to EQUIPMENT
-- (incident_id in the two junction tables is the leading column of their primary key index.)

-- ---------- Columns used in WHERE / ORDER BY ----------
CREATE INDEX idx_incident_incident_date ON incident (incident_date) TABLESPACE lethalguards_idx;  -- date range reports, ORDER BY date
CREATE INDEX idx_incident_severity      ON incident (severity)      TABLESPACE lethalguards_idx;  -- filter by severity

-- ---------- UNIQUE FUNCTION-BASED index: at most one Lead guard per incident ----------
-- The CASE returns the incident_id only for Lead rows and NULL otherwise. Oracle does not store
-- all-NULL keys, so Backup rows are ignored and each incident can have only one Lead row.
CREATE UNIQUE INDEX idx_incident_guard_lead
  ON incident_guard (CASE WHEN guard_role = 'Lead' THEN incident_id END)
  TABLESPACE lethalguards_idx;

SELECT index_name, table_name, uniqueness, tablespace_name
FROM   user_indexes
WHERE  table_name IN ('CLIENT','GUARD','INCIDENT_TYPE','ALERT_SOURCE','EQUIPMENT','SITE','INCIDENT',
                      'INCIDENT_GUARD','INCIDENT_EQUIPMENT')
ORDER  BY table_name, index_name;

-- The before / after execution plan is shown in queries/index_plan_demo.sql,
-- which is run after the data is loaded (an empty table gives no meaningful plan).
