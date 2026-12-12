-- ============================================================
-- File    : 07_load_tables.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 9 - move the clean data into the final tables, parent tables first
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SHOW USER

-- Start from empty tables so the script can be re-run (children first, then parents).
DELETE FROM incident_equipment;
DELETE FROM incident_guard;
DELETE FROM incident;
DELETE FROM site;
DELETE FROM equipment;
DELETE FROM alert_source;
DELETE FROM incident_type;
DELETE FROM guard;
DELETE FROM client;
COMMIT;

-- ===== PARENT TABLES =====
INSERT INTO client (client_name, client_sector)
SELECT client_name, MIN(client_sector)
FROM   stg_incident_typed
GROUP  BY client_name;

INSERT INTO guard (guard_id, guard_rank)
SELECT guard_code, MIN(guard_rank)
FROM  (SELECT lead_guard_code   AS guard_code, lead_guard_rank   AS guard_rank FROM stg_incident_typed
       UNION ALL
       SELECT backup_guard_code, backup_guard_rank FROM stg_incident_typed WHERE backup_guard_code IS NOT NULL)
GROUP  BY guard_code;

INSERT INTO incident_type (type_name)
SELECT DISTINCT incident_type FROM stg_incident_typed;

INSERT INTO alert_source (source_name)
SELECT DISTINCT alert_source FROM stg_incident_typed WHERE alert_source IS NOT NULL;

-- equipment_used holds a list such as "Radio;Torch": split it into one row per item
INSERT INTO equipment (equipment_name)
SELECT DISTINCT TRIM(REGEXP_SUBSTR(t.equipment_used, '[^;]+', 1, x.lvl))
FROM   stg_incident_typed t
CROSS JOIN LATERAL (SELECT LEVEL AS lvl FROM dual
                    CONNECT BY LEVEL <= REGEXP_COUNT(t.equipment_used, ';') + 1) x
WHERE  t.equipment_used IS NOT NULL;

-- ===== CHILD TABLES, level 1 =====
INSERT INTO site (client_id, site_name, district)
SELECT c.client_id, t.site_name, MIN(t.site_district)
FROM   stg_incident_typed t
JOIN   client c ON c.client_name = t.client_name
GROUP  BY c.client_id, t.site_name;

-- ===== CHILD TABLES, level 2 =====
INSERT INTO incident (incident_id, site_id, type_id, source_id, incident_date, incident_time,
                      severity, status, police_called, response_minutes, cost_rwf)
SELECT t.incident_id, s.site_id, ty.type_id, a.source_id, t.incident_date, t.incident_time,
       t.severity, t.status, t.police_called, t.response_minutes, t.cost_rwf
FROM   stg_incident_typed t
JOIN   site s           ON s.site_name   = t.site_name
JOIN   incident_type ty ON ty.type_name  = t.incident_type
LEFT JOIN alert_source a ON a.source_name = t.alert_source;

-- ===== CHILD TABLES, level 3 (junction tables) =====
INSERT INTO incident_guard (incident_id, guard_id, guard_role)
SELECT incident_id, lead_guard_code, 'Lead' FROM stg_incident_typed
UNION ALL
SELECT incident_id, backup_guard_code, 'Backup' FROM stg_incident_typed WHERE backup_guard_code IS NOT NULL;

INSERT INTO incident_equipment (incident_id, equipment_id)
SELECT DISTINCT t.incident_id, e.equipment_id
FROM   stg_incident_typed t
CROSS JOIN LATERAL (SELECT LEVEL AS lvl FROM dual
                    CONNECT BY LEVEL <= REGEXP_COUNT(t.equipment_used, ';') + 1) x
JOIN   equipment e ON e.equipment_name = TRIM(REGEXP_SUBSTR(t.equipment_used, '[^;]+', 1, x.lvl))
WHERE  t.equipment_used IS NOT NULL;

COMMIT;

-- Row counts of the final tables
SELECT 'CLIENT' AS table_name, COUNT(*) AS row_count FROM client
UNION ALL SELECT 'SITE', COUNT(*) FROM site
UNION ALL SELECT 'GUARD', COUNT(*) FROM guard
UNION ALL SELECT 'INCIDENT_TYPE', COUNT(*) FROM incident_type
UNION ALL SELECT 'ALERT_SOURCE', COUNT(*) FROM alert_source
UNION ALL SELECT 'EQUIPMENT', COUNT(*) FROM equipment
UNION ALL SELECT 'INCIDENT', COUNT(*) FROM incident
UNION ALL SELECT 'INCIDENT_GUARD', COUNT(*) FROM incident_guard
UNION ALL SELECT 'INCIDENT_EQUIPMENT', COUNT(*) FROM incident_equipment;
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
