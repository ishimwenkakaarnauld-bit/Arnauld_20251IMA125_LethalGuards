# LETHAL GUARDS: Phase 1: Business Process Modeling

**Student:** ISHIMWE NKAKA Arnauld
**Student ID:** 20251IMA125
**Project:** LETHAL GUARDS, a modern security company with modern innovations

---

## 1. Business Process: Alarm Incident Response and Guard Dispatch

**Purpose:** Detect a security event at a client site, verify it, dispatch the nearest available guard, and resolve and record the incident.

**Objectives:** Respond within a target time (for example, under 5 minutes), reduce false alarms, and keep an auditable record of every incident.

**Expected outcome:** The incident is resolved, the client is notified, and a complete report is stored.

**Problem addressed:** Slow manual dispatch, unverified false alarms, and missing incident records.

**Why it is important:** It is the core service clients pay for, and it affects client trust, guard safety, and legal liability.

---

## 2. Actors and Responsibilities

| Actor | Responsibility |
|---|---|
| Client | Owns the site, receives alerts, confirms or denies incidents |
| Smart Alarm/IoT and CCTV AI System | Detects events (intrusion, panic button) and sends alerts automatically |
| Control Room Operator | Verifies the alert, creates the incident, and contacts the client |
| Dispatcher/Field Supervisor | Selects the nearest available guard and assigns the response |
| Security Guard | Goes to the site, assesses it, and submits a report |
| Operations Manager | Reviews incident reports, KPIs, and recurring problems |
| Police/Emergency Services (external) | Called when the incident is serious |

---

## 3. Business Process Model

The diagram below is a BPMN / UML Activity Diagram with swimlanes, one lane per actor.

![Process Diagram](diagram.png)

**Process flow:**

1. **Start:** The alarm/CCTV system detects an event and sends an alert.
2. The operator receives the alert and retrieves the site and client details.
3. **Decision: Is it a real threat?** The operator checks CCTV and calls the client.
   - **No:** Mark it as a false alarm, update the log, and **end**.
   - **Yes:** Create the incident record.
4. The dispatcher retrieves available guards and their locations, then assigns the nearest one.
5. The guard accepts and the status changes to "On the way". If the guard declines, the dispatcher reassigns.
6. The guard arrives and assesses the site.
7. **Decision: Is police support needed?**
   - **Yes:** The operator contacts the police.
   - **No:** The guard handles the situation.
8. The guard submits an incident report and closes the case.
9. The operator notifies the client and archives the incident.
10. The manager reviews the report. **End.**

---

## 4. Data-Generating Activities

| Activity | Operation | Information generated or used |
|---|---|---|
| Receive alert | Create | Alert ID, timestamp, sensor and site |
| Look up client and site | Retrieve | Client details, contacts, site layout |
| Create the incident | Create | Incident ID, type, severity, status |
| Mark a false alarm | Update | Status and reason |
| Check guard availability | Retrieve | Guard status and location |
| Assign a guard | Create/Update | Assignment record, guard status |
| Guard status updates | Update | On the way, arrived, resolved, with times |
| Submit the report | Create | Findings, actions taken, evidence |
| Close and archive | Update/Archive | Final status, closing time |
| Manager review | Retrieve | Reports and response-time KPIs |

---

## 5. Process Explanation

The process begins when an alarm sensor or AI-enabled camera at a client's site detects an unusual event and sends an automatic alert to the control room. The control room operator receives it, retrieves the client and site details, and verifies the threat by checking the live camera feed and calling the client. If it is a false alarm, the operator records the reason and closes the case. If it is real, the operator creates an incident record and passes it to the dispatcher.

The dispatcher checks which guards are available and nearest to the site and assigns one. The guard accepts, travels to the site, and updates their status along the way. On arrival, the guard assesses the situation and decides whether police support is needed, in which case the operator contacts emergency services. The guard then submits a report with findings, actions, and evidence.

The operator informs the client of the outcome and archives the incident. The operations manager reviews reports and metrics such as response time and false-alarm rate to improve staffing and routes. Information moves between actors through the shared system, so every decision and status change is recorded. This supports faster responses, accountability to clients, and data-driven management decisions.
