-- Runs the whole Phase 5 build in the correct order. Start SQL*Plus inside the plsql folder:
--   cd plsql
--   sqlplus arnauld_admin@fri_20251ima125_arnauld_lg_db
--   @run_all.sql
SET ECHO ON
@@00_setup_config.sql
@@functions/01_fn_get_config_num.sql
@@functions/02_fn_sla_minutes.sql
@@functions/03_fn_incident_start.sql
@@functions/04_fn_guard_is_available.sql
@@functions/05_fn_calc_incident_cost.sql
@@procedures/06_log_incident.sql
@@procedures/07_assign_guard.sql
@@procedures/08_assign_equipment.sql
@@procedures/09_close_incident.sql
@@procedures/10_escalate_overdue_incidents.sql
@@packages/11_incident_ops_pkg_spec.sql
@@packages/12_incident_ops_pkg_body.sql
