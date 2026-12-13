# Test log - Phase VI (weekday/holiday rule, audit, injection)

Expected results are written before running. After running the scripts, `tests/22_test_report.sql` prints every row of
`test_results`: copy `actual_result` and `status` into the last two columns (the order of the rows follows this table).

| Script | Case | What is tested | Expected | Actual | PASS / FAIL |
|---|---|---|---|---|---|
| 24_test_rule_enforcement.sql | NORMAL | INSERT on CLIENT on a Monday is denied | `ERR-20101` | | |
| 24_test_rule_enforcement.sql | NORMAL | UPDATE on CLIENT on a Monday is denied | `ERR-20101` | | |
| 24_test_rule_enforcement.sql | NORMAL | DELETE on CLIENT on a Monday is denied | `ERR-20101` | | |
| 24_test_rule_enforcement.sql | NORMAL | INSERT on INCIDENT (compound trigger) on a Monday is denied | `ERR-20101` | | |
| 24_test_rule_enforcement.sql | NORMAL | UPDATE on INCIDENT (compound trigger) on a Monday is denied | `ERR-20101` | | |
| 24_test_rule_enforcement.sql | NORMAL | DELETE on INCIDENT (compound trigger) on a Monday is denied | `ERR-20101` | | |
| 24_test_rule_enforcement.sql | NORMAL | INSERT on INCIDENT_GUARD on a Wednesday is denied | `ERR-20101` | | |
| 24_test_rule_enforcement.sql | NORMAL | INSERT on CLIENT on a Saturday is allowed | `ALLOWED` | | |
| 24_test_rule_enforcement.sql | NORMAL | UPDATE on CLIENT on a Saturday is allowed | `ALLOWED` | | |
| 24_test_rule_enforcement.sql | NORMAL | DELETE on CLIENT on a Saturday is allowed | `ALLOWED` | | |
| 24_test_rule_enforcement.sql | NORMAL | INSERT on INCIDENT (compound trigger) on a Saturday is allowed | `ALLOWED` | | |
| 24_test_rule_enforcement.sql | NORMAL | INSERT on CLIENT on a Sunday is allowed | `ALLOWED` | | |
| 24_test_rule_enforcement.sql | EDGE | Friday (last weekday) is denied | `ERR-20101` | | |
| 24_test_rule_enforcement.sql | EDGE | Saturday right after Friday is allowed | `ALLOWED` | | |
| 24_test_rule_enforcement.sql | EDGE | Monday right after the weekend is denied | `ERR-20101` | | |
| 24_test_rule_enforcement.sql | EDGE | last day of the year (Thursday 31 Dec) is denied | `ERR-20101` | | |
| 24_test_rule_enforcement.sql | NORMAL | INSERT on CLIENT on Boxing Day (a Saturday holiday) is denied | `ERR-20102` | | |
| 24_test_rule_enforcement.sql | NORMAL | UPDATE on CLIENT on Boxing Day (a Saturday holiday) is denied | `ERR-20102` | | |
| 24_test_rule_enforcement.sql | NORMAL | DELETE on CLIENT on Boxing Day (a Saturday holiday) is denied | `ERR-20102` | | |
| 24_test_rule_enforcement.sql | NORMAL | INSERT on INCIDENT (compound trigger) on a holiday is denied | `ERR-20102` | | |
| 24_test_rule_enforcement.sql | EDGE | holiday that falls on a weekday (Christmas, Friday) is reported as a holiday | `ERR-20102` | | |
| 24_test_rule_enforcement.sql | EDGE | New Year's Day (year change, Friday) is denied as a holiday | `ERR-20102` | | |
| 24_test_rule_enforcement.sql | EDGE | Day after New Year (Saturday holiday) is denied | `ERR-20102` | | |
| 24_test_rule_enforcement.sql | EDGE | Sunday after the holidays (3 Jan 2027) is allowed | `ALLOWED` | | |
| 24_test_rule_enforcement.sql | NORMAL | weekday message names the rule and the day | `CLEAR` | | |
| 24_test_rule_enforcement.sql | NORMAL | holiday message names the holiday | `CLEAR` | | |
| 24_test_rule_enforcement.sql | INVALID | if the rule cannot be checked the change is denied (fail closed) | `ERR-20103` | | |
| 25_test_audit_log.sql | NORMAL | a denied attempt is saved in the audit log even though the change was cancelled and rolled back | `PERSISTED` | | |
| 25_test_audit_log.sql | NORMAL | the audit row holds the name of the user who tried | `ARNAULD_ADMIN` | | |
| 25_test_audit_log.sql | NORMAL | the denied row records the operation and a DENIED result | `INSERT:DENIED` | | |
| 25_test_audit_log.sql | NORMAL | the denied row keeps the clear reason shown to the user | `DENIED: INSERT, UPDATE and DELETE are not allowed on weekdays%` | | |
| 25_test_audit_log.sql | NORMAL | an allowed attempt on CLIENT is logged as ALLOWED | `ALLOWED` | | |
| 25_test_audit_log.sql | NORMAL | the compound trigger logs one row with the number of rows changed (3 inserted) | `3` | | |
| 25_test_audit_log.sql | EDGE | a statement that changes 0 rows is still logged (rows_affected = 0) | `0` | | |
| 25_test_audit_log.sql | INVALID | an audit row cannot be changed (append-only) | `ERR-20104` | | |
| 25_test_audit_log.sql | INVALID | an audit row cannot be deleted (append-only) | `ERR-20104` | | |
| 26_test_sql_injection.sql | NORMAL | a normal search text finds incidents | `FOUND` | | |
| 26_test_sql_injection.sql | INVALID | injection in the text ( x' OR '1'='1 ) returns 0 rows: it is treated as plain text | `0` | | |
| 26_test_sql_injection.sql | INVALID | injection that tries to add a UNION query returns 0 rows | `0` | | |
| 26_test_sql_injection.sql | INVALID | injection in the sort column is rejected with -20006 | `ERR-20006` | | |
| 26_test_sql_injection.sql | INVALID | sort column used to read another table is rejected with -20006 | `ERR-20006` | | |
| 26_test_sql_injection.sql | INVALID | the CLIENT table still exists after the attacks | `1` | | |
| 26_test_sql_injection.sql | EDGE | wildcards typed by the user are treated as text (a single % finds nothing) | `0` | | |
| 26_test_sql_injection.sql | INVALID | search text longer than 100 characters is rejected | `ERR-20006` | | |
| 26_test_sql_injection.sql | INVALID | SAME attack on the UNSAFE demo returns rows: this is what the safe version prevents | `VULNERABLE` | | |

**Privilege tests** (`tests/27_test_privileges.sql`, shown as screenshots because they connect as other users):

| What is tested | Expected |
|---|---|
| Viewer reads `vw_incident_report` | a row count is returned |
| Viewer INSERT into a table | ORA-00942 or ORA-01031 |
| Viewer reads `dml_audit_log` | ORA-00942 |
| Viewer calls a procedure | PLS-00201 / ORA-06550 (no EXECUTE privilege) |
| Operator direct DELETE or UPDATE on a table | ORA-01031 |
| Operator reads `dml_audit_log` | ORA-00942 |
| Operator sets the rule test date | PLS-00201 / ORA-06550 |
| Operator registers an incident on a (simulated) Monday | ORA-20101, the rule applies even with the privilege |
| Auditor reads the denied attempt of `LG_OPERATOR` | the denied row is visible |
| Auditor DELETE on the audit log | ORA-01031 |

Total automated tests: 45.
