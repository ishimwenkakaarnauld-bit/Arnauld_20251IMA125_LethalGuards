# Trace folder - SQL Trace and TKPROF (Phase VI, Task 5)

This folder must hold the **real TKPROF output** of two transactions. TKPROF files can only be produced by running
the traces on the Oracle server, so they are **not included here**: after you run the steps below, put the two
formatted files in this folder with these names:

- `txn_a_dispatch_tkprof.txt`
- `txn_b_escalate_tkprof.txt`

## The two transactions

| | Transaction A | Transaction B |
|---|---|---|
| Script | `txn_a_dispatch_25_incidents.sql` | `txn_b_escalate_stale.sql` |
| What it does | 25 separate calls of `pkg_dispatch.dispatch_incident` | 1 call of `prc_escalate_stale_incidents` (cursor + BULK COLLECT + FORALL) |
| Style | many small statements, one call per incident | one bulk operation |

Both run on a simulated Saturday (the weekday rule blocks data changes on real weekdays) and end with `ROLLBACK`.

## Steps (repeat for A, then for B)

1. In SQL*Plus or SQL Developer, connected as `arnauld_admin` to the PDB, edit `00_start_trace.sql` so the identifier is
   `LG_TXN_A` (or `LG_TXN_B`), then run it. Copy the trace file path it prints.
2. Run the transaction script (`txn_a_dispatch_25_incidents.sql` or `txn_b_escalate_stale.sql`).
3. Run `00_stop_trace.sql`.
4. On the database server, format the trace file (use the path from step 1):

```
tkprof /path/to/<instance>_ora_<pid>_LG_TXN_A.trc txn_a_dispatch_tkprof.txt sys=no waits=yes sort=prsela,exeela,fchela
tkprof /path/to/<instance>_ora_<pid>_LG_TXN_B.trc txn_b_escalate_tkprof.txt sys=no waits=yes sort=prsela,exeela,fchela
```

   If the database runs in a container: `docker exec -it <container> bash`, run `tkprof` there, then copy the files out
   with `docker cp <container>:/path/txn_a_dispatch_tkprof.txt .`.
5. Fill in `COMPARISON.md` from the two TKPROF files (parse, execute and fetch counts and times), and write your
   conclusion in section 4 of the report.

## What to look for

- **Parse / execute / fetch counts**: how many times each statement was parsed and executed (`count` column).
- **cpu and elapsed**: where the time goes. Pay attention to the recursive statements of the audit log: every data
  change writes an audit row in an autonomous transaction, and each audit row commits.
- **Totals at the bottom**: OVERALL TOTALS FOR ALL NON-RECURSIVE STATEMENTS and ... RECURSIVE STATEMENTS.
