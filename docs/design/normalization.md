# Phase II - Normalization (UNF -> 1NF -> 2NF -> 3NF)

**Dataset:** `data/raw/security_incidents_raw.csv` (612 rows, one wide flat file, one row = one security incident response).
All rows below are **real rows copied from the raw file**. The sample is 3 incidents (INC-0002, INC-0007, INC-0001), chosen because they are free of the quality problems listed in `data/dataset_card.md`. Cleaning is left for Phase IV.

## UNF - Unnormalised form

The raw file stores each incident on one row. Three things break the relational rules:

- the **repeating group** of guards (`lead_guard_*`, `backup_guard_*`) sits in columns instead of rows,
- the **list** `equipment_used` holds several values in one cell (separated by `;`),
- client, site and guard details are **repeated** on every incident.

| incident_id | incident_date | client_name | client_sector | site_name | site_district | lead_guard_code | lead_guard_rank | backup_guard_code | backup_guard_rank | equipment_used |
|---|---|---|---|---|---|---|---|---|---|---|
| INC-0002 | 2026-01-01 | Rusizi Cement Works | Manufacturing | Rusizi Cement Works - Warehouse | Rusizi | G017 | Guard | G014 | Guard | Metal Detector;Body Camera |
| INC-0007 | 2026-01-03 | Musanze Textiles Ltd | Manufacturing | Musanze Textiles Ltd - Main Building | Musanze | G010 | Senior Guard | G035 | Guard | Patrol Vehicle;Pepper Spray |
| INC-0001 | 2026-01-01 | Huye Care Clinic | Healthcare | Huye Care Clinic - Warehouse | Huye | G030 | Guard | *(empty)* | *(empty)* | Metal Detector |

## 1NF - First Normal Form

**What changed:** removed the repeating groups. Every cell now holds one value, and each repeating group becomes its own relation with its own key.

- Guard columns moved into `INCIDENT_GUARD`, one row per guard per incident. Key: (incident_id, guard_code).
- The `equipment_used` list moved into `INCIDENT_EQUIPMENT`, one row per item. Key: (incident_id, equipment_name).

**INCIDENT** (key: incident_id)

| incident_id | incident_date | incident_time | alert_source | incident_type | severity | status | client_name | client_sector | site_name | site_district | police_called | response_minutes | cost_rwf |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| INC-0002 | 2026-01-01 | 08:53 | CCTV AI | Medical Emergency | High | Resolved | Rusizi Cement Works | Manufacturing | Rusizi Cement Works - Warehouse | Rusizi | N | 33 | 78,000 RWF |
| INC-0007 | 2026-01-03 | 08:20 | Door Sensor | Suspicious Person | Medium | False Alarm | Musanze Textiles Ltd | Manufacturing | Musanze Textiles Ltd - Main Building | Musanze | N | 8 | 37,000 RWF |
| INC-0001 | 2026-01-01 | 02:41 | Panic Button | Equipment Fault | Medium | Resolved | Huye Care Clinic | Healthcare | Huye Care Clinic - Warehouse | Huye | N | 11 | 36,000 RWF |

**INCIDENT_GUARD** (key: incident_id, guard_code)

| incident_id | guard_code | guard_role | guard_rank |
|---|---|---|---|
| INC-0002 | G017 | Lead | Guard |
| INC-0002 | G014 | Backup | Guard |
| INC-0007 | G010 | Lead | Senior Guard |
| INC-0007 | G035 | Backup | Guard |
| INC-0001 | G030 | Lead | Guard |

**INCIDENT_EQUIPMENT** (key: incident_id, equipment_name)

| incident_id | equipment_name |
|---|---|
| INC-0002 | Metal Detector |
| INC-0002 | Body Camera |
| INC-0007 | Patrol Vehicle |
| INC-0007 | Pepper Spray |
| INC-0001 | Metal Detector |

## 2NF - Second Normal Form

**Dependency removed (partial dependency):** in `INCIDENT_GUARD`, `guard_rank` depends only on `guard_code`, not on the whole key (incident_id, guard_code), so it moves to a new `GUARD` table. `guard_role` depends on the whole key and stays. `INCIDENT` and `INCIDENT_EQUIPMENT` need no change: `INCIDENT` has a single-column key, so partial dependencies are impossible, and `INCIDENT_EQUIPMENT` has no non-key columns.

**GUARD** (key: guard_code)

| guard_code | guard_rank |
|---|---|
| G017 | Guard |
| G014 | Guard |
| G010 | Senior Guard |
| G035 | Guard |
| G030 | Guard |

**INCIDENT_GUARD** (key: incident_id, guard_code)

| incident_id | guard_code | guard_role |
|---|---|---|
| INC-0002 | G017 | Lead |
| INC-0002 | G014 | Backup |
| INC-0007 | G010 | Lead |
| INC-0007 | G035 | Backup |
| INC-0001 | G030 | Lead |

## 3NF - Third Normal Form

**Dependencies removed (transitive dependencies), one by one:**

1. `client_sector` depends on `client_name`, not on `incident_id` (incident_id -> client_name -> client_sector), so clients move to **CLIENT**.
2. `site_district` depends on `site_name`, and `site_name` identifies the client that owns it (incident_id -> site_name -> site_district, client_name), so sites move to **SITE** with a foreign key to CLIENT.
3. `incident_type` and `alert_source` are repeated text values, so they move to the lookup tables **INCIDENT_TYPE** and **ALERT_SOURCE**, and INCIDENT keeps only their keys.
4. `equipment_name` is a repeated value, so it moves to **EQUIPMENT**, and `INCIDENT_EQUIPMENT` becomes a junction table of keys. Together with `INCIDENT_GUARD`, it resolves the two many-to-many relationships (incident - guard and incident - equipment).

Surrogate numeric keys are used for clients, sites, types, sources and equipment. `guard_id` keeps the pseudonymous guard code (for example G001), which already identifies a guard uniquely.

**CLIENT**

| client_id | client_name | client_sector |
|---|---|---|
| 11 | Rusizi Cement Works | Manufacturing |
| 7 | Musanze Textiles Ltd | Manufacturing |
| 2 | Huye Care Clinic | Healthcare |

**SITE**

| site_id | client_id | site_name | district |
|---|---|---|---|
| 29 | 11 | Rusizi Cement Works - Warehouse | Rusizi |
| 18 | 7 | Musanze Textiles Ltd - Main Building | Musanze |
| 7 | 2 | Huye Care Clinic - Warehouse | Huye |

**GUARD**

| guard_id | guard_rank |
|---|---|
| G017 | Guard |
| G014 | Guard |
| G010 | Senior Guard |
| G035 | Guard |
| G030 | Guard |

**INCIDENT_TYPE** (full table has 8 rows; sample)

| type_id | type_name |
|---|---|
| 4 | Medical Emergency |
| 6 | Suspicious Person |
| 1 | Equipment Fault |

**ALERT_SOURCE** (full table has 6 rows; sample)

| source_id | source_name |
|---|---|
| 1 | CCTV AI |
| 3 | Door Sensor |
| 5 | Panic Button |

**EQUIPMENT** (full table has 8 rows; sample)

| equipment_id | equipment_name |
|---|---|
| 4 | Metal Detector |
| 2 | Body Camera |
| 5 | Patrol Vehicle |
| 6 | Pepper Spray |

**INCIDENT**

| incident_id | site_id | type_id | source_id | incident_date | incident_time | severity | status | police_called | response_minutes | cost_rwf |
|---|---|---|---|---|---|---|---|---|---|---|
| INC-0002 | 29 | 4 | 1 | 2026-01-01 | 08:53 | High | Resolved | N | 33 | 78,000 RWF |
| INC-0007 | 18 | 6 | 3 | 2026-01-03 | 08:20 | Medium | False Alarm | N | 8 | 37,000 RWF |
| INC-0001 | 7 | 1 | 5 | 2026-01-01 | 02:41 | Medium | Resolved | N | 11 | 36,000 RWF |

**INCIDENT_GUARD**

| incident_id | guard_id | guard_role |
|---|---|---|
| INC-0002 | G017 | Lead |
| INC-0002 | G014 | Backup |
| INC-0007 | G010 | Lead |
| INC-0007 | G035 | Backup |
| INC-0001 | G030 | Lead |

**INCIDENT_EQUIPMENT**

| incident_id | equipment_id |
|---|---|
| INC-0002 | 4 |
| INC-0002 | 2 |
| INC-0007 | 5 |
| INC-0007 | 6 |
| INC-0001 | 4 |

## Result

9 related tables in 3NF: CLIENT, SITE, GUARD, INCIDENT_TYPE, ALERT_SOURCE, EQUIPMENT, INCIDENT, INCIDENT_GUARD, INCIDENT_EQUIPMENT. See `erd.png` for the logical ERD and `data_dictionary.md` for every column.

## Field mapping: every raw field to its target

| Raw field | Target table.column | Type conversion needed (Phase IV cleaning checklist) |
|---|---|---|
| incident_id | INCIDENT.incident_id | None. Remove 12 duplicate rows first |
| incident_date | INCIDENT.incident_date | Text to DATE. Two formats exist (YYYY-MM-DD and DD/MM/YYYY); 21 blanks to resolve |
| incident_time | INCIDENT.incident_time | Text "HH:MM" to a time value (or combine with the date into one timestamp) |
| alert_source | ALERT_SOURCE.source_name, INCIDENT.source_id | Look up or insert the source, store its key |
| incident_type | INCIDENT_TYPE.type_name, INCIDENT.type_id | Look up or insert the type, store its key |
| severity | INCIDENT.severity | None, but 17 blanks to resolve |
| status | INCIDENT.status | None |
| client_name | CLIENT.client_name | Trim spaces |
| client_sector | CLIENT.client_sector | None |
| site_name | SITE.site_name | None |
| site_district | SITE.district | Trim, fix case, remove the word "District" (23 spellings of 7 real districts) |
| lead_guard_code | INCIDENT_GUARD.guard_id (guard_role = 'Lead') | None |
| lead_guard_rank | GUARD.guard_rank | None (one rank per guard) |
| backup_guard_code | INCIDENT_GUARD.guard_id (guard_role = 'Backup') | Only create a row when the value is present (378 rows have a backup) |
| backup_guard_rank | GUARD.guard_rank | None (same guard, same rank) |
| equipment_used | EQUIPMENT.equipment_name, INCIDENT_EQUIPMENT | Split on ";" into one row per item |
| police_called | INCIDENT.police_called | Standardise Yes/No to Y/N |
| response_minutes | INCIDENT.response_minutes | Text to NUMBER; set 0 or negative values to NULL |
| cost_rwf | INCIDENT.cost_rwf | Text such as "36,000 RWF" to NUMBER (strip " RWF" and commas) |
| export_batch | *(dropped)* | Dropped: a system label added by the export ("BATCH-2026-12"), it carries no business meaning |
