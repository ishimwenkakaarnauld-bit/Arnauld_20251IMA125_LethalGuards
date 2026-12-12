-- ============================================================
-- File    : queries/test_queries.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 6 and 10 - test queries: joins, GROUP BY, subqueries and the three views
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 220
SET PAGESIZE 100
SHOW USER
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT ---- Q1 JOIN: latest 10 incidents with client, site and type
SELECT * FROM (
  SELECT i.incident_id, i.incident_date, c.client_name, s.site_name, t.type_name, i.severity
  FROM   incident i
  JOIN   site s          ON s.site_id   = i.site_id
  JOIN   client c        ON c.client_id = s.client_id
  JOIN   incident_type t ON t.type_id   = i.type_id
  ORDER  BY i.incident_date DESC, i.incident_id)
WHERE ROWNUM <= 10;

PROMPT ---- Q2 JOIN (junction tables): guards and equipment for one incident
SELECT ig.incident_id, ig.guard_role, g.guard_id, g.guard_rank, e.equipment_name
FROM   incident_guard ig
JOIN   guard g                  ON g.guard_id = ig.guard_id
LEFT JOIN incident_equipment ie ON ie.incident_id = ig.incident_id
LEFT JOIN equipment e           ON e.equipment_id = ie.equipment_id
WHERE  ig.incident_id = (SELECT MIN(incident_id) FROM incident_equipment)
ORDER  BY ig.guard_role, e.equipment_name;

PROMPT ---- Q3 GROUP BY: incidents and average response time per incident type
SELECT t.type_name, COUNT(*) AS incidents, ROUND(AVG(i.response_minutes), 1) AS avg_response_min
FROM   incident i JOIN incident_type t ON t.type_id = i.type_id
GROUP  BY t.type_name
ORDER  BY incidents DESC;

PROMPT ---- Q4 GROUP BY + HAVING: districts with more than 60 incidents
SELECT s.district, COUNT(*) AS incidents, SUM(i.cost_rwf) AS total_cost_rwf
FROM   incident i JOIN site s ON s.site_id = i.site_id
GROUP  BY s.district
HAVING COUNT(*) > 60
ORDER  BY incidents DESC;

PROMPT ---- Q5 SUBQUERY: guards who were Lead on more incidents than the average guard
SELECT guard_id, lead_count
FROM  (SELECT guard_id, COUNT(*) AS lead_count FROM incident_guard WHERE guard_role = 'Lead' GROUP BY guard_id)
WHERE lead_count > (SELECT AVG(cnt) FROM (SELECT COUNT(*) AS cnt FROM incident_guard WHERE guard_role = 'Lead' GROUP BY guard_id))
ORDER BY lead_count DESC;

PROMPT ---- Q6 SUBQUERY (NOT EXISTS): clients that never had a Critical incident
SELECT c.client_name
FROM   client c
WHERE  NOT EXISTS (SELECT 1 FROM site s JOIN incident i ON i.site_id = s.site_id
                   WHERE  s.client_id = c.client_id AND i.severity = 'Critical');

PROMPT ---- Q7 Incidents where police were called, by severity
SELECT severity, police_called, COUNT(*) AS incidents
FROM   incident
GROUP  BY severity, police_called
ORDER  BY severity, police_called;

PROMPT ---- V1 view: vw_incident_report (first 10 rows)
SELECT * FROM vw_incident_report WHERE ROWNUM <= 10;

PROMPT ---- V2 view: vw_monthly_client_summary (first 10 rows)
SELECT * FROM vw_monthly_client_summary ORDER BY incident_month, client_name FETCH FIRST 10 ROWS ONLY;

PROMPT ---- V3 view: vw_serious_incidents (count and first 10 rows)
SELECT COUNT(*) AS serious_incidents FROM vw_serious_incidents;
SELECT * FROM vw_serious_incidents WHERE ROWNUM <= 10;
