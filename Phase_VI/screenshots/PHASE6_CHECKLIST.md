# Phase VI - Screenshots checklist (LETHAL GUARDS)

Every screenshot must show the PDB name `fri_20251ima125_arnauld_lg_db` (the scripts print it as `pdb_name`) and the
date and time. Use these names, and insert each one in `docs/phase6_report.pdf` next to the matching test.

| File name | Script | Test it proves (from "Tests to Show") |
|---|---|---|
| p6_01_tables_and_holidays.png | plsql/triggers/24 | HOLIDAYS and audit log created, holidays listed |
| p6_02_triggers_created.png | plsql/triggers/32 and 33 | the 9 rule triggers with status ENABLED |
| p6_03_weekday_denied.png | tests/24_test_rule_enforcement.sql | INSERT, UPDATE and DELETE on a weekday are denied |
| p6_04_weekend_allowed.png | tests/24 | INSERT on a weekend is allowed |
| p6_05_holiday_denied.png | tests/24 | INSERT on a holiday is denied |
| p6_06_audit_log_users.png | queries/audit_log_queries.sql (Q1, Q2) | every attempt appears in the audit log with the user's name |
| p6_07_error_message.png | the SQL*Plus / SQL Developer error text of a denied INSERT | the error message is clear to the user |
| p6_08_test_report.png | tests/22_test_report.sql | PASS / FAIL of all automated tests |
| p6_09_tkprof_a.png and p6_10_tkprof_b.png | trace/ | TKPROF output for both traced transactions |
| p6_11_sql_injection.png | tests/26_test_sql_injection.sql | an SQL injection attempt fails (and works on the unsafe demo) |
| p6_12_privileges.png | tests/27_test_privileges.sql | a user without the required privileges is blocked |
| p6_13_security_setup.png | plsql/triggers/37 | roles, users and privileges |

Also put in the repo (not screenshots): `trace/txn_a_dispatch_tkprof.txt` and `trace/txn_b_escalate_tkprof.txt`
(real TKPROF output, see `trace/README.md`) and `docs/phase6_report.pdf`.
