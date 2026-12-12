-- ============================================================
-- File    : plsql/analytics/13_window_function_queries.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Five window-function queries, each with the business question it answers
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
COLUMN site_name FORMAT A32
COLUMN type_name FORMAT A22

-- ------------------------------------------------------------
-- Q1 RANK + RATIO_TO_REPORT
-- Business question: inside each district, which sites have the most incidents, and what share
-- of the district's incidents does each site carry? Decision: where to place extra patrols.
-- ------------------------------------------------------------
WITH site_counts AS (
  SELECT s.site_id, s.site_name, s.district, COUNT(i.incident_id) AS incident_count
  FROM   site s
  LEFT JOIN incident i ON i.site_id = s.site_id
  GROUP  BY s.site_id, s.site_name, s.district
)
SELECT district,
       site_name,
       incident_count,
       RANK() OVER (PARTITION BY district ORDER BY incident_count DESC)                     AS rank_in_district,
       ROUND(RATIO_TO_REPORT(incident_count) OVER (PARTITION BY district) * 100, 1)        AS pct_of_district
FROM   site_counts
ORDER  BY district, rank_in_district, site_name;

-- ------------------------------------------------------------
-- Q2 LAG
-- Business question: how many days passed between one incident and the previous one at the same
-- site? Decision: short gaps show repeat trouble, so the client should review that site's security.
-- ------------------------------------------------------------
SELECT s.site_name,
       i.incident_id,
       i.incident_date,
       t.type_name,
       LAG(i.incident_date) OVER (PARTITION BY i.site_id ORDER BY i.incident_date, i.incident_time, i.incident_id) AS previous_incident_date,
       i.incident_date - LAG(i.incident_date) OVER (PARTITION BY i.site_id ORDER BY i.incident_date, i.incident_time, i.incident_id) AS days_since_previous
FROM   incident i
JOIN   site s          ON s.site_id = i.site_id
JOIN   incident_type t ON t.type_id = i.type_id
ORDER  BY s.site_name, i.incident_date, i.incident_time, i.incident_id;

-- ------------------------------------------------------------
-- Q3 SUM running total + LAG month-over-month
-- Business question: what is the monthly incident cost, the running total so far, and the % change
-- from the previous month? Decision: management sees if costs are climbing and adjusts the budget.
-- ------------------------------------------------------------
WITH monthly AS (
  SELECT TRUNC(incident_date, 'MM') AS month_start,
         COUNT(*)                   AS incidents,
         NVL(SUM(cost_rwf), 0)      AS cost_rwf
  FROM   incident
  GROUP  BY TRUNC(incident_date, 'MM')
)
SELECT TO_CHAR(month_start, 'YYYY-MM') AS incident_month,
       incidents,
       cost_rwf,
       SUM(cost_rwf) OVER (ORDER BY month_start ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_rwf,
       LAG(cost_rwf) OVER (ORDER BY month_start)                                                  AS previous_month_cost,
       ROUND((cost_rwf - LAG(cost_rwf) OVER (ORDER BY month_start))
             / NULLIF(LAG(cost_rwf) OVER (ORDER BY month_start), 0) * 100, 1)                    AS pct_change
FROM   monthly
ORDER  BY month_start;

-- ------------------------------------------------------------
-- Q4 DENSE_RANK + ROW_NUMBER
-- Business question: among guards of the same rank, who responds fastest on average when leading,
-- and how many incidents did each lead? Decision: pick candidates for promotion or for Lead duty.
-- ------------------------------------------------------------
WITH guard_stats AS (
  SELECT g.guard_id,
         g.guard_rank,
         COUNT(*)                          AS lead_incidents,
         ROUND(AVG(i.response_minutes), 1) AS avg_response_minutes
  FROM   guard g
  JOIN   incident_guard ig ON ig.guard_id = g.guard_id AND ig.guard_role = 'Lead'
  JOIN   incident i        ON i.incident_id = ig.incident_id
  GROUP  BY g.guard_id, g.guard_rank
)
SELECT guard_rank,
       guard_id,
       lead_incidents,
       avg_response_minutes,
       DENSE_RANK() OVER (PARTITION BY guard_rank ORDER BY avg_response_minutes ASC NULLS LAST) AS speed_rank_in_rank,
       ROW_NUMBER() OVER (PARTITION BY guard_rank ORDER BY lead_incidents DESC, guard_id)        AS workload_order_in_rank
FROM   guard_stats
ORDER  BY guard_rank, speed_rank_in_rank, guard_id;

-- ------------------------------------------------------------
-- Q5 AVG moving window (current + 2 previous rows)
-- Business question: is response time at a site getting better or worse, smoothing out one-off
-- slow incidents? Decision: a rising average means the site needs more guards or a faster alert route.
-- ------------------------------------------------------------
SELECT s.site_name,
       i.incident_id,
       i.incident_date,
       i.response_minutes,
       ROUND(AVG(i.response_minutes) OVER (
               PARTITION BY i.site_id
               ORDER BY i.incident_date, i.incident_time, i.incident_id
               ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 1) AS moving_avg_3_incidents
FROM   incident i
JOIN   site s ON s.site_id = i.site_id
WHERE  i.response_minutes IS NOT NULL
ORDER  BY s.site_name, i.incident_date, i.incident_time, i.incident_id;
