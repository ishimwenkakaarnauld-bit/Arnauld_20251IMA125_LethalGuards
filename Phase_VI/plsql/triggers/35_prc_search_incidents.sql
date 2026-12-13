-- ============================================================
-- File    : plsql/triggers/35_prc_search_incidents.sql
-- Name    : ISHIMWE NKAKA Arnauld
-- Student : 20251IMA125
-- Group   : fri
-- Project : LETHAL GUARDS
-- Purpose : Procedure: incident search written to resist SQL injection (bind variable + whitelist + DBMS_ASSERT)
-- Run as  : arnauld_admin connected to the PDB fri_20251ima125_arnauld_lg_db
-- ============================================================

SET ECHO ON
-- WHERE INJECTION COULD HAPPEN: this is the only place in my code where text typed by a user reaches a SQL
-- statement, and it needs dynamic SQL because the sort column changes. Everywhere else the code uses static SQL
-- with PL/SQL variables, which Oracle always passes as bind variables.
-- DEFENCES: (1) the search text is a BIND VARIABLE (:txt), never joined into the SQL text, and its LIKE wildcards
-- are escaped; (2) the sort column is checked against a WHITELIST and then with DBMS_ASSERT.SIMPLE_SQL_NAME;
-- (3) the length of the text is limited.
-- Parameters: p_site_text, p_sort_column (IN); o_result (OUT SYS_REFCURSOR).
-- Error codes: -20006 missing/too long text or a sort column that is not allowed, -20099 unexpected error.
CREATE OR REPLACE PROCEDURE prc_search_incidents (
  p_site_text    IN  VARCHAR2,
  p_sort_column  IN  VARCHAR2 DEFAULT 'INCIDENT_DATE',
  o_result       OUT SYS_REFCURSOR)
IS
  v_sort    VARCHAR2(30);
  v_text    VARCHAR2(200);
  v_sql     VARCHAR2(1000);
  v_code    NUMBER;
  v_msg     VARCHAR2(4000);
BEGIN
  IF p_site_text IS NULL OR LENGTH(p_site_text) > 100 THEN
    RAISE_APPLICATION_ERROR(-20006, 'The search text is required and must be at most 100 characters.');
  END IF;

  v_sort := UPPER(TRIM(p_sort_column));
  IF v_sort IS NULL OR v_sort NOT IN ('INCIDENT_DATE', 'SEVERITY', 'COST_RWF', 'INCIDENT_ID') THEN
    RAISE_APPLICATION_ERROR(-20006, 'Sort column "' || SUBSTR(p_sort_column, 1, 30) || '" is not allowed. Use INCIDENT_DATE, SEVERITY, COST_RWF or INCIDENT_ID.');
  END IF;
  v_sort := DBMS_ASSERT.SIMPLE_SQL_NAME(v_sort);          -- second layer: must be one plain SQL name

  -- escape the LIKE wildcards so the user's text is searched as plain text
  v_text := REPLACE(REPLACE(REPLACE(UPPER(p_site_text), '\', '\\'), '%', '\%'), '_', '\_');

  v_sql := 'SELECT i.incident_id, i.incident_date, i.severity, s.site_name '
        || 'FROM incident i JOIN site s ON s.site_id = i.site_id '
        || 'WHERE UPPER(s.site_name) LIKE ''%'' || :txt || ''%'' ESCAPE ''\'' '
        || 'ORDER BY i.' || v_sort;

  OPEN o_result FOR v_sql USING v_text;                    -- the text travels as a bind value
EXCEPTION
  WHEN OTHERS THEN
    v_code := SQLCODE;
    v_msg  := SQLERRM;
    IF v_code BETWEEN -20999 AND -20000 THEN
      RAISE;
    ELSE
      prc_log_error('prc_search_incidents', v_code, v_msg, 'sort=' || SUBSTR(p_sort_column, 1, 30));
      RAISE_APPLICATION_ERROR(-20099, 'Unexpected error in prc_search_incidents. Details were written to error_log.');
    END IF;
END prc_search_incidents;
/
SHOW ERRORS
