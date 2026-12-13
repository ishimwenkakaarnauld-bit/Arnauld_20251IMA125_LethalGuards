# plsql/triggers - Phase VI: weekday / holiday rule, audit log, security

**Rule:** employees cannot INSERT, UPDATE or DELETE on weekdays (Monday-Friday) or on public holidays of the upcoming
month. Holiday dates are stored in the `HOLIDAYS` table. Every attempt, allowed or denied, is written to `DML_AUDIT_LOG`.

## Run order (as `arnauld_admin`, in the PDB, after Phases IV and V)

| Script | What it creates |
|---|---|
| `24_holidays_and_audit_tables.sql` | `HOLIDAYS` (with sample Rwandan public holidays) and `DML_AUDIT_LOG` |
| `25_fn_rule_today.sql` | `fn_rule_today`: today's date, or a test date when one is set |
| `26_prc_simulated_date.sql` | `prc_set_simulated_date`, `prc_clear_simulated_date` (for testing, administrator only) |
| `27_fn_upcoming_window_end.sql` | `fn_upcoming_window_end`: end of the upcoming-month window |
| `28_fn_dml_rule_status.sql` | **Task 2 function**: ALLOWED, WEEKDAY or HOLIDAY |
| `29_fn_denial_message.sql` | the clear message shown when a change is denied |
| `30_prc_log_dml_attempt.sql` | writes one audit row (autonomous transaction) |
| `31_prc_enforce_dml_rule.sql` | applies the rule, logs, and blocks with ORA-20101 / ORA-20102 |
| `32_simple_triggers.sql` | **simple triggers** on 8 tables + the append-only audit log trigger |
| `33_compound_trigger_incident.sql` | **the compound trigger** on `INCIDENT` |
| `35_prc_search_incidents.sql` | search procedure written to resist SQL injection |
| `36_vw_upcoming_holidays.sql` | view of the holidays in the upcoming-month window |
| `37_security_roles_users.sql` | profile, 3 roles, 3 least-privilege users |
| `00_rule_switch.sql` | switch the rule triggers off / on (administrator, when needed) |

Error codes: -20101 weekday, -20102 holiday, -20103 rule could not be checked (change denied for safety),
-20104 audit log is append-only, -20105 audit log unavailable (change denied).

## Important: the rule also blocks Phase IV and V scripts on weekdays

Once the triggers exist, loading data (`database/dml/`) and running the Phase V tests changes data, so they are denied
Monday-Friday. Run them on a Saturday or Sunday, or pretend it is a weekend:

```sql
EXEC prc_set_simulated_date(DATE '2026-12-19');   -- a Saturday
-- run the scripts
EXEC prc_clear_simulated_date;
```

Never leave a simulated date set in normal use: it switches the rule to that day.
