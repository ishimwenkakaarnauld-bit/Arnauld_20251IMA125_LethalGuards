-- ============================================================
-- File    : 10_validation.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 10 - compare row counts, check for orphans and confirm constraints are ENABLED and VALIDATED
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SHOW USER
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT ---- 1. Row counts: staging versus final tables
-- Expected with the Phase II dataset: raw 612 rows -> 12 exact duplicates removed -> 600 incidents
-- -> 38 set aside (21 missing incident_date + 17 missing severity) -> 562 incidents loaded.
COLUMN what FORMAT A55
SELECT 'stg_incident_raw (all rows loaded from the CSV)'      AS what, COUNT(*) AS row_count FROM stg_incident_raw
UNION ALL SELECT 'stg_incident_clean (after removing duplicates)',      COUNT(*) FROM stg_incident_clean
UNION ALL SELECT 'stg_incident_reject (set aside, missing required value)', COUNT(*) FROM stg_incident_reject
UNION ALL SELECT 'stg_incident_typed (ready to load)',                  COUNT(*) FROM stg_incident_typed
UNION ALL SELECT 'INCIDENT (final table)',                              COUNT(*) FROM incident
UNION ALL SELECT 'CLIENT',             COUNT(*) FROM client
UNION ALL SELECT 'SITE',               COUNT(*) FROM site
UNION ALL SELECT 'GUARD',              COUNT(*) FROM guard
UNION ALL SELECT 'INCIDENT_TYPE',      COUNT(*) FROM incident_type
UNION ALL SELECT 'ALERT_SOURCE',       COUNT(*) FROM alert_source
UNION ALL SELECT 'EQUIPMENT',          COUNT(*) FROM equipment
UNION ALL SELECT 'INCIDENT_GUARD',     COUNT(*) FROM incident_guard
UNION ALL SELECT 'INCIDENT_EQUIPMENT', COUNT(*) FROM incident_equipment;

PROMPT ---- The difference between staging and INCIDENT, explained:
SELECT (SELECT COUNT(*) FROM stg_incident_raw)                         AS staging_rows,
       (SELECT COUNT(*) FROM stg_incident_raw) - (SELECT COUNT(*) FROM stg_incident_clean) AS duplicates_removed,
       (SELECT COUNT(*) FROM stg_incident_reject)                      AS set_aside,
       (SELECT COUNT(*) FROM incident)                                 AS loaded_incidents,
       (SELECT COUNT(*) FROM stg_incident_clean) - (SELECT COUNT(*) FROM stg_incident_reject) - (SELECT COUNT(*) FROM incident) AS unexplained_difference
FROM   dual;

PROMPT ---- 2. Orphan check: child rows without a parent (every result must be 0)
SELECT 'site -> client'                   AS fk, COUNT(*) AS orphans FROM site s              WHERE NOT EXISTS (SELECT 1 FROM client c        WHERE c.client_id   = s.client_id)
UNION ALL SELECT 'incident -> site',               COUNT(*) FROM incident i                   WHERE NOT EXISTS (SELECT 1 FROM site s          WHERE s.site_id     = i.site_id)
UNION ALL SELECT 'incident -> incident_type',      COUNT(*) FROM incident i                   WHERE NOT EXISTS (SELECT 1 FROM incident_type t WHERE t.type_id     = i.type_id)
UNION ALL SELECT 'incident -> alert_source',       COUNT(*) FROM incident i                   WHERE i.source_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM alert_source a WHERE a.source_id = i.source_id)
UNION ALL SELECT 'incident_guard -> incident',     COUNT(*) FROM incident_guard ig            WHERE NOT EXISTS (SELECT 1 FROM incident i      WHERE i.incident_id = ig.incident_id)
UNION ALL SELECT 'incident_guard -> guard',        COUNT(*) FROM incident_guard ig            WHERE NOT EXISTS (SELECT 1 FROM guard g         WHERE g.guard_id    = ig.guard_id)
UNION ALL SELECT 'incident_equipment -> incident', COUNT(*) FROM incident_equipment ie        WHERE NOT EXISTS (SELECT 1 FROM incident i      WHERE i.incident_id = ie.incident_id)
UNION ALL SELECT 'incident_equipment -> equipment',COUNT(*) FROM incident_equipment ie        WHERE NOT EXISTS (SELECT 1 FROM equipment e     WHERE e.equipment_id = ie.equipment_id);

PROMPT ---- 3. Every constraint must be ENABLED and VALIDATED
SELECT status, validated, COUNT(*) AS constraints
FROM   user_constraints
WHERE  table_name IN ('CLIENT','GUARD','INCIDENT_TYPE','ALERT_SOURCE','EQUIPMENT','SITE','INCIDENT',
                      'INCIDENT_GUARD','INCIDENT_EQUIPMENT')
GROUP  BY status, validated;

PROMPT ---- Constraints that are NOT enabled and validated (expect no rows)
SELECT constraint_name, table_name, status, validated
FROM   user_constraints
WHERE  table_name IN ('CLIENT','GUARD','INCIDENT_TYPE','ALERT_SOURCE','EQUIPMENT','SITE','INCIDENT',
                      'INCIDENT_GUARD','INCIDENT_EQUIPMENT')
AND    (status <> 'ENABLED' OR validated <> 'VALIDATED');

PROMPT ---- Constraints that still have a system-generated name (expect no rows)
SELECT constraint_name, table_name FROM user_constraints
WHERE  constraint_name LIKE 'SYS\_C%' ESCAPE '\';

PROMPT ---- 4. Test with a join, GROUP BY and a subquery (more in queries/test_queries.sql)
SELECT c.client_name, COUNT(*) AS incidents
FROM   incident i JOIN site s ON s.site_id = i.site_id JOIN client c ON c.client_id = s.client_id
GROUP  BY c.client_name ORDER BY incidents DESC;

SELECT incident_id, severity, cost_rwf
FROM   incident
WHERE  cost_rwf > (SELECT AVG(cost_rwf) FROM incident)
AND    ROWNUM <= 10;
