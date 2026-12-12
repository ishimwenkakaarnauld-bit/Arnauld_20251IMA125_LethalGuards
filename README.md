<!--
  File    : plsql/README.md
  Name    : ISHIMWE NKAKA Arnauld
  Student : 20251IMA125
  Group   : fri
  Project : LETHAL GUARDS
  PDB     : fri_20251ima125_arnauld_lg_db
-->

# Phase V - PL/SQL Development (LETHAL GUARDS)

Business logic for the security incident response database, written on the nine tables built in Phase IV.

## What was built

| Component | Objects | Question answered |
|---|---|---|
| Procedures (5) | `log_incident`, `assign_guard`, `assign_equipment`, `close_incident`, `escalate_overdue_incidents` | Which tasks change data, and which parameters do they need? |
| Functions (5) | `fn_get_config_num`, `fn_sla_minutes`, `fn_incident_start`, `fn_guard_is_available`, `fn_calc_incident_cost` | What must be calculated, validated or looked up, and where is it called from? |
| Package (1) | `incident_ops_pkg` (public: `assign_team`, `escalate_overdue_bulk`, `incident_summary`; private: `log_step`, `count_team`) | What belongs together, and what stays hidden? |
| Explicit cursor (1) | `c_under_review` in `escalate_overdue_incidents` (row by row); `c_overdue` in the package (BULK COLLECT + FORALL) | Which process handles many rows? |
| Window functions (5) | `analytics/13_window_function_queries.sql` (RANK, RATIO_TO_REPORT, LAG, running SUM, DENSE_RANK, ROW_NUMBER, moving AVG) | Which business questions need ranking, previous-row comparison or running totals? |
| Exception handling | Every subprogram; error codes -20001 to -20020 | What can go wrong, and what does the user see? |
| Transactions | `incident_ops_pkg.assign_team` with `SAVEPOINT` | Which operations succeed or fail as one unit? |

## How to run

```
cd plsql
sqlplus arnauld_admin@fri_20251ima125_arnauld_lg_db
@run_all.sql                    -- builds everything in the right order
@analytics/13_window_function_queries.sql
@../tests/14_compile_check.sql
@../tests/15_test_phase5.sql    -- writes tests/test_results.txt
```

Scripts are numbered in the order they must be run (00 setup, 01-05 functions, 06-10 procedures, 11-12 package, 13 analytics, 14-15 tests).

## Design Questions

**1. Which business problem does each procedure and function solve, and why should that logic live in the database?**

| Object | Problem it solves |
|---|---|
| `log_incident` | The control room must record every incident the same way: valid site, type, severity and time, with the default status "Under Review". |
| `assign_guard` | Supervisors dispatch guards. The rules: only open incidents, one Lead per incident, a guard cannot be on the same incident twice, and a guard cannot be overloaded. |
| `assign_equipment` | Records which equipment was used, only on open incidents and never twice. |
| `close_incident` | Closes an incident as Resolved or False Alarm. An incident cannot be Resolved without a Lead guard, and the standard cost is filled in when nobody supplies one. |
| `escalate_overdue_incidents` | Finds incidents still "Under Review" after their response deadline so a supervisor can act. |
| `fn_sla_minutes`, `fn_get_config_num` | One place that knows the response deadline per severity. |
| `fn_incident_start` | The table stores the date and the time separately (time as text); this joins them into one DATE for time calculations. |
| `fn_guard_is_available` | Answers "can this guard take another incident?" from one rule. |
| `fn_calc_incident_cost` | Standard cost: severity base + guards + equipment. |

The logic lives in the database because the incident data is reached from more than one place (the control-room screen, the CSV loader, SQL scripts, future mobile apps). If the rules were in one application, any other path could bypass them and create bad data, for example two Lead guards or a Resolved incident with nobody leading it. In the database the rules are enforced once, for everyone, next to the data and the constraints. It also means fewer round trips between application and database, and access can be limited to `EXECUTE` on the procedures.

**2. How will the code keep working if the data type or size of a column changes later?**

Every parameter and variable that holds table data is declared with `%TYPE` (for example `incident.incident_id%TYPE`) and every cursor row with `%ROWTYPE`. If `incident_id` grows from VARCHAR2(10) to VARCHAR2(20), the code picks up the new size automatically: Oracle marks the dependent objects invalid and recompiles them the next time they are used, with no edits needed. Counters and totals use `NUMBER` or `PLS_INTEGER` rather than a fixed size.

**3. Which values might change in the future, and how are they kept out of the code?**

Response deadlines per severity, cost rates, and the maximum open incidents per guard are all stored in the table `app_config` (`00_setup_config.sql`) and read through `fn_get_config_num`. To change a deadline, an `UPDATE` on one row is enough and no procedure is recompiled. The batch size of the bulk process is a named constant in the package specification. The allowed status, severity and role words come from the CHECK constraints of Phase IV; the code uses the same words, so if a constraint changes, the matching words in the code must change too.

**4. Which Oracle errors can each subprogram raise, and how are they turned into messages a user can understand?**

| Oracle situation | Handled in | User sees |
|---|---|---|
| `NO_DATA_FOUND` (unknown incident or config row) | `fn_get_config_num`, `fn_incident_start`, `fn_calc_incident_cost`, `assign_guard`, `assign_equipment`, `close_incident`, `incident_summary` | -20004 "Incident ... does not exist" or -20014 "Setting ... is missing" |
| `DUP_VAL_ON_INDEX` (ORA-00001, two users racing for the same row) | `log_incident`, `assign_guard`, `assign_equipment` | -20016, -20009 or -20011 with a "refresh and retry" message |
| ORA-02290 check constraint (via `PRAGMA EXCEPTION_INIT`) | `log_incident`, `close_incident` | -20017 "A value breaks a business rule" |
| `NO_DATA_FOUND` inside the severity lookup | `fn_sla_minutes` | -20003 "Unknown severity" |
| Cursor left open by an error | `escalate_overdue_incidents`, `escalate_overdue_bulk` | The cursor is closed, then the original error is re-raised |

Business-rule errors raised with `RAISE_APPLICATION_ERROR`:

| Code | Meaning | Code | Meaning |
|---|---|---|---|
| -20001 | Site does not exist | -20011 | Equipment already on the incident |
| -20002 | Incident type or alert source does not exist | -20012 | Invalid closing status |
| -20003 | Unknown severity | -20013 | Cannot Resolve without a Lead guard |
| -20004 | Incident does not exist | -20014 | Setting missing from APP_CONFIG |
| -20005 | Incident already closed | -20015 | Invalid time (not HH24:MI) |
| -20006 | Guard does not exist | -20016 | Duplicate incident id |
| -20007 | Guard has too many open incidents | -20017 | Check constraint broken |
| -20008 | Incident already has a Lead | -20018 | Invalid guard role |
| -20009 | Guard already on the incident | -20019 | Negative cost or response minutes |
| -20010 | Equipment does not exist | -20020 | Dry-run flag is not Y or N |

No subprogram uses a bare `WHEN OTHERS THEN NULL`: unexpected errors are re-raised so nothing fails silently.

**5. Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?**

In the calling program. None of the procedures commits. A single procedure is only one step of a bigger job: logging an incident and then assigning a Lead, a Backup and equipment is one unit of work, and if a procedure committed by itself, a later failure could not undo the earlier steps and we would be left with half-finished incidents. With the commit in the caller, `incident_ops_pkg.assign_team` can undo its own steps with `ROLLBACK TO SAVEPOINT` and the caller decides when the whole job is final. It also lets the test script run everything and `ROLLBACK` at the end, leaving the real data untouched.

**6. What does each window-function result tell you about the business, and what decision could someone make from it?**

| Query | What it shows | Decision |
|---|---|---|
| Q1 `RANK` + `RATIO_TO_REPORT` | Sites ranked by incident count inside their district, with the share of the district's incidents | Where to place extra patrols |
| Q2 `LAG` | Days between an incident and the previous one at the same site | Short gaps mean repeat trouble: ask the client to review that site's security |
| Q3 running `SUM` + `LAG` | Monthly cost, cumulative cost, and % change against the previous month | Budget and pricing decisions when costs climb |
| Q4 `DENSE_RANK` + `ROW_NUMBER` | Guards of the same rank ordered by average response time as Lead, with workload order | Who to promote or make Lead more often |
| Q5 moving `AVG` | Average response over the last 3 incidents at each site | A rising average means the site needs more guards or a faster alert route |

**7. How will you prove that every object you created compiled without errors?**

Each script ends with `SHOW ERRORS`, which prints nothing when the compile is clean. Then `tests/14_compile_check.sql` lists every function, procedure, package and package body from `USER_OBJECTS` (all must show `VALID`) and queries `USER_ERRORS` (must return "no rows selected"). Screenshots of both, with the PDB name `fri_20251ima125_arnauld_lg_db` visible, are in `screenshots/`.

**8. What naming convention will you use for procedures, functions, packages, cursors, exceptions, parameters and variables, and why does a convention matter?**

| Item | Convention | Example |
|---|---|---|
| Procedures | verb + noun, lowercase with underscores | `assign_guard` |
| Functions | `fn_` prefix | `fn_sla_minutes` |
| Packages | `_pkg` suffix | `incident_ops_pkg` |
| Cursors | `c_` prefix | `c_under_review` |
| Exceptions | `e_` prefix | `e_check_violated` |
| Parameters | `p_` prefix | `p_incident_id` |
| Local variables | `v_` prefix | `v_status` |
| Record variables | `r_` prefix | `r_inc` |
| Constants | `c_` prefix, uppercase meaning | `c_default_batch_size` |
| Config keys | UPPER_CASE with a group prefix | `SLA_MIN_HIGH` |

A convention matters because a parameter named `p_status` can never be confused with the column `status` (an unprefixed name can silently change what a query means), a reader can tell at a glance what kind of object a name refers to, and the whole team can read and maintain each other's code.

## Test summary

`tests/15_test_phase5.sql` runs 40 checks: normal inputs (T01-T09), edge cases on the business-rule boundaries (T10-T16), invalid inputs and the exact error each must raise (T17-T35), and the all-or-nothing transaction proof (T36-T40). Expected and actual values for every test are printed side by side and saved in `tests/test_results.txt`. The test creates its own guards (TG01-TG06) and rolls everything back at the end.
