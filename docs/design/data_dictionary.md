# Data Dictionary - LETHAL GUARDS (logical design, no Oracle data types yet)

![ERD](erd.png)

### CLIENT

A company that buys security services.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| client_id | Identifier of the client | Yes | Yes | PK |
| client_name | Name of the client company | Yes | Yes |  |
| client_sector | Business sector (Retail, Banking ...) | Yes | No |  |

### SITE

A physical location protected for a client.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| site_id | Identifier of the site | Yes | Yes | PK |
| client_id | Client that owns the site | Yes | No | FK -> CLIENT |
| site_name | Name of the site | Yes | Yes |  |
| district | District where the site is | Yes | No |  |

### GUARD

A security guard, identified by a pseudonymous code (no personal data).

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| guard_id | Guard code, for example G012 | Yes | Yes | PK |
| guard_rank | Guard, Senior Guard or Supervisor | Yes | No |  |

### INCIDENT_TYPE

Lookup of incident kinds.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| type_id | Identifier of the type | Yes | Yes | PK |
| type_name | Intrusion, Fire Alarm ... | Yes | Yes |  |

### ALERT_SOURCE

Lookup of what raised an alert.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| source_id | Identifier of the source | Yes | Yes | PK |
| source_name | CCTV AI, Door Sensor ... | Yes | Yes |  |

### EQUIPMENT

Equipment that guards can take to an incident.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| equipment_id | Identifier of the equipment | Yes | Yes | PK |
| equipment_name | Radio, Torch, Body Camera ... | Yes | Yes |  |

### INCIDENT

One security incident and its response.

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| incident_id | Incident reference (INC-0001 ...) | Yes | Yes | PK |
| site_id | Site where it happened | Yes | No | FK -> SITE |
| type_id | Kind of incident | Yes | No | FK -> INCIDENT_TYPE |
| source_id | What raised the alert | Yes | No | FK -> ALERT_SOURCE |
| incident_date | Date the incident was raised | Yes | No |  |
| incident_time | Time of day it was raised | Yes | No |  |
| severity | Low, Medium, High or Critical | Yes | No |  |
| status | Resolved, Escalated, False Alarm or Under Review | Yes | No |  |
| police_called | Y if police were called, N if not | Yes | No |  |
| response_minutes | Minutes taken to reach the site | No | No |  |
| cost_rwf | Cost of the response in RWF | No | No |  |

### INCIDENT_GUARD

Junction table: which guards responded to which incident (many-to-many).

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| incident_id | Incident | Yes | No | PK, FK -> INCIDENT |
| guard_id | Guard who responded | Yes | No | PK, FK -> GUARD |
| guard_role | Lead or Backup | Yes | No |  |

### INCIDENT_EQUIPMENT

Junction table: which equipment was used at which incident (many-to-many).

| Column | Meaning | Required | Unique | Key |
|---|---|---|---|---|
| incident_id | Incident | Yes | No | PK, FK -> INCIDENT |
| equipment_id | Equipment used | Yes | No | PK, FK -> EQUIPMENT |

**Relationships (crow's foot):** CLIENT 1 - 1..N SITE; SITE 1 - 0..N INCIDENT; INCIDENT_TYPE 1 - 0..N INCIDENT; ALERT_SOURCE 1 - 0..N INCIDENT; INCIDENT 1 - 1..N INCIDENT_GUARD (a lead guard is mandatory); GUARD 1 - 0..N INCIDENT_GUARD; INCIDENT 1 - 0..N INCIDENT_EQUIPMENT; EQUIPMENT 1 - 0..N INCIDENT_EQUIPMENT.
