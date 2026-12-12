-- ============================================================
-- File    : 04_views.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Task 6 - reporting view, summary view and protected view
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SHOW USER

-- 1. REPORTING VIEW: joins six tables into one readable incident report for the control room.
--    LEFT JOIN on alert_source because the alert source is optional.
CREATE OR REPLACE VIEW vw_incident_report AS
SELECT i.incident_id,
       i.incident_date,
       i.incident_time,
       c.client_name,
       s.site_name,
       s.district,
       t.type_name       AS incident_type,
       a.source_name     AS alert_source,
       i.severity,
       i.status,
       lg.guard_id       AS lead_guard,
       i.response_minutes,
       i.cost_rwf
FROM   incident i
JOIN   site s           ON s.site_id   = i.site_id
JOIN   client c         ON c.client_id = s.client_id
JOIN   incident_type t  ON t.type_id   = i.type_id
LEFT JOIN alert_source a ON a.source_id = i.source_id
LEFT JOIN incident_guard lg ON lg.incident_id = i.incident_id AND lg.guard_role = 'Lead';

-- 2. SUMMARY VIEW (GROUP BY): incidents, average response time and total cost per client and month,
--    for the operations manager's monthly review.
CREATE OR REPLACE VIEW vw_monthly_client_summary AS
SELECT c.client_name,
       TO_CHAR(i.incident_date, 'YYYY-MM')   AS incident_month,
       COUNT(*)                              AS incident_count,
       ROUND(AVG(i.response_minutes), 1)     AS avg_response_minutes,
       SUM(i.cost_rwf)                       AS total_cost_rwf
FROM   incident i
JOIN   site s   ON s.site_id   = i.site_id
JOIN   client c ON c.client_id = s.client_id
GROUP  BY c.client_name, TO_CHAR(i.incident_date, 'YYYY-MM');

-- 3. PROTECTED VIEW: WITH CHECK OPTION.
--    A view of High and Critical incidents. WITH CHECK OPTION stops anyone from inserting or
--    updating a row through the view in a way that would make it disappear from the view
--    (for example changing the severity to Low). I chose CHECK OPTION instead of READ ONLY because
--    supervisors still need to update status and response data on serious incidents through this
--    view, but must not be able to downgrade them silently.
CREATE OR REPLACE VIEW vw_serious_incidents AS
SELECT incident_id, site_id, type_id, source_id, incident_date, incident_time,
       severity, status, police_called, response_minutes, cost_rwf
FROM   incident
WHERE  severity IN ('High', 'Critical')
WITH CHECK OPTION CONSTRAINT ck_vw_serious_incidents;

SELECT view_name FROM user_views ORDER BY view_name;
-- The views are queried, with results, in queries/test_queries.sql after the data is loaded.
