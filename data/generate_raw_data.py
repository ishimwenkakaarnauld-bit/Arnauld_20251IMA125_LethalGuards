"""
LETHAL GUARDS - Phase II raw dataset generator.
Creates data/raw/security_incidents_raw.csv (one wide, flat, messy CSV).
No personal data is generated: guards are identified only by pseudonymous codes,
and clients/sites are fictional organisations. Seed fixed so the file is reproducible.
"""
import csv, random
from datetime import date, timedelta

random.seed(42)
N_UNIQUE = 600

clients = [("Imena Shopping Mall","Retail"),("Nyarutarama Gardens Apartments","Residential"),
           ("Umurage Bank","Banking"),("Ibiyaga Lake Hotel","Hospitality"),
           ("Huye Care Clinic","Healthcare"),("Musanze Textiles Ltd","Manufacturing"),
           ("Kicukiro Logistics Hub","Logistics"),("Rubavu Border Warehouse","Logistics"),
           ("Remera Tech Park","Technology"),("Kimironko Traders Co-op","Retail"),
           ("Rusizi Cement Works","Manufacturing"),("Gasabo Hill School","Education")]
kigali = ["Nyarugenge","Gasabo","Kicukiro"]
fixed_district = {"Ibiyaga Lake Hotel":"Rubavu","Huye Care Clinic":"Huye","Musanze Textiles Ltd":"Musanze",
                  "Rubavu Border Warehouse":"Rubavu","Rusizi Cement Works":"Rusizi"}
labels = ["Main Building","Warehouse","Parking Area","Branch Office"]

sites = []   # (site_name, client_name, client_sector, district)
for cname, sector in clients:
    for lab in labels[:random.choice([2,3,3,4])]:
        d = fixed_district.get(cname) or random.choice(kigali)
        sites.append((f"{cname} - {lab}", cname, sector, d))

guards = {}
for i in range(1, 41):
    rank = "Supervisor" if i <= 4 else ("Senior Guard" if i <= 12 else "Guard")
    guards[f"G{i:03d}"] = rank
guard_codes = list(guards)

equipment = ["Radio","Torch","Body Camera","Pepper Spray","Baton","First Aid Kit","Metal Detector","Patrol Vehicle"]
types = {"Intrusion":["High","Critical","Medium"],"Fire Alarm":["High","Critical","Medium"],
         "Panic Button":["High","Critical"],"Theft":["Medium","High"],"Vandalism":["Low","Medium"],
         "Suspicious Person":["Low","Medium"],"Equipment Fault":["Low","Low","Medium"],
         "Medical Emergency":["High","Medium","Critical"]}
sources = ["CCTV AI","Door Sensor","Motion Sensor","Panic Button","Client Call","Patrol Report"]
statuses = ["Resolved"]*70 + ["Escalated"]*12 + ["False Alarm"]*14 + ["Under Review"]*4
base_cost = {"Low":15000,"Medium":30000,"High":60000,"Critical":120000}

start = date(2026,1,1); span = (date(2026,11,30) - start).days
dates = sorted(start + timedelta(days=random.randint(0, span)) for _ in range(N_UNIQUE))

rows = []
for n, d in enumerate(dates, 1):
    sname, cname, sector, dist = random.choice(sites)
    itype = random.choice(list(types)); sev = random.choice(types[itype])
    status = random.choice(statuses)
    lead = random.choice(guard_codes)
    backup = random.choice([g for g in guard_codes if g != lead]) if random.random() < 0.6 else ""
    eq = ";".join(random.sample(equipment, random.choice([1,2,2,3]))) if random.random() > 0.08 else ""
    police = "Y" if (status == "Escalated" or sev == "Critical") else ("Y" if random.random() < 0.05 else "N")
    cost = int(round(base_cost[sev] * random.uniform(0.8, 1.4) / 500) * 500)
    rows.append({
        "incident_id": f"INC-{n:04d}", "incident_date": d.isoformat(),
        "incident_time": f"{random.randint(0,23):02d}:{random.randint(0,59):02d}",
        "alert_source": random.choice(sources), "incident_type": itype, "severity": sev, "status": status,
        "client_name": cname, "client_sector": sector, "site_name": sname, "site_district": dist,
        "lead_guard_code": lead, "lead_guard_rank": guards[lead],
        "backup_guard_code": backup, "backup_guard_rank": guards[backup] if backup else "",
        "equipment_used": eq, "police_called": police,
        "response_minutes": str(random.randint(3, 45)),
        "cost_rwf": f"{cost:,} RWF", "export_batch": "BATCH-2026-12"})

idx = list(range(len(rows)))
random.shuffle(idx)
def take(k): 
    global idx
    out, idx = idx[:k], idx[k:]
    return out

# --- inject real-world mess (counts are measured afterwards in the dataset card) ---
for i in take(21): rows[i]["incident_date"] = ""                                   # missing dates
for i in take(55):                                                                  # mixed date format
    y,m,dd = rows[i]["incident_date"].split("-"); rows[i]["incident_date"] = f"{dd}/{m}/{y}"
for i in take(17): rows[i]["severity"] = ""                                         # missing severity
for i in take(9):  rows[i]["cost_rwf"] = rows[i]["cost_rwf"].replace(",", "").replace(" RWF"," RWF")  # no thousands comma
for i in take(15): rows[i]["response_minutes"] = ""                                 # missing response time
for i in take(7):  rows[i]["response_minutes"] = random.choice(["0","-1","-5"])     # impossible values
for i in take(11): rows[i]["police_called"] = {"Y":"Yes","N":"No"}[rows[i]["police_called"]]
for i in take(70):                                                                  # district spellings
    d = rows[i]["site_district"]
    rows[i]["site_district"] = random.choice([d.lower(), d.upper(), d + " ", d + " District"]) if d in kigali else d.lower()

# exact duplicate rows
for i in random.sample(range(len(rows)), 12):
    rows.insert(random.randint(0, len(rows)), dict(rows[i]))

with open("raw/security_incidents_raw.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
    w.writeheader(); w.writerows(rows)
print(len(rows), "rows written")
