-- ============================================================
-- File    : plsql/procedures/10_escalate_overdue_incidents.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Procedure - EXPLICIT CURSOR: escalate incidents still Under Review past their response deadline (row by row)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
SET LINESIZE 200

-- p_dry_run = 'Y' only counts; 'N' really changes the status. p_as_of lets the tests fix the clock.
-- No COMMIT here: the calling program decides when the work is final.
CREATE OR REPLACE PROCEDURE escalate_overdue_incidents (
  p_as_of           IN  DATE     DEFAULT SYSDATE,
  p_dry_run         IN  VARCHAR2 DEFAULT 'Y',
  p_escalated_count OUT PLS_INTEGER
)
IS
  CURSOR c_under_review IS
    SELECT incident_id,
           severity,
           TO_DATE(TO_CHAR(incident_date, 'YYYY-MM-DD') || ' ' || incident_time, 'YYYY-MM-DD HH24:MI') AS start_dt
    FROM   incident
    WHERE  status = 'Under Review'
    ORDER  BY incident_date, incident_time, incident_id;

  r_inc     c_under_review%ROWTYPE;
  v_elapsed NUMBER;
BEGIN
  IF p_dry_run NOT IN ('Y', 'N') THEN
    RAISE_APPLICATION_ERROR(-20020, 'p_dry_run must be Y or N.');
  END IF;

  p_escalated_count := 0;

  OPEN c_under_review;
  LOOP
    FETCH c_under_review INTO r_inc;
    EXIT WHEN c_under_review%NOTFOUND;

    v_elapsed := (p_as_of - r_inc.start_dt) * 24 * 60;   -- minutes since the incident started

    IF v_elapsed > fn_sla_minutes(r_inc.severity) THEN
      IF p_dry_run = 'N' THEN
        UPDATE incident
        SET    status = 'Escalated'
        WHERE  incident_id = r_inc.incident_id
        AND    status = 'Under Review';
      END IF;
      p_escalated_count := p_escalated_count + 1;
    END IF;
  END LOOP;
  CLOSE c_under_review;
EXCEPTION
  WHEN OTHERS THEN
    IF c_under_review%ISOPEN THEN
      CLOSE c_under_review;
    END IF;
    RAISE;
END escalate_overdue_incidents;
/
SHOW ERRORS
