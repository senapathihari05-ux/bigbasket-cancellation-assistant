"""Seeded generator for the synthetic cluster extract. Writes orders_raw.csv, ops.db, test_questions.csv and transcript_v0.md. Do not edit."""
import csv, random, sqlite3, datetime as dt

r = random.Random(2608)
def rnd(n): return int(r.random() * n)
def pick(seq): return seq[rnd(len(seq))]
def wpick(pairs):
    x, c = r.random(), 0.0
    for v, w in pairs:
        c += w
        if x < c: return v
    return pairs[-1][0]

STORES = [
 ("041","Banjara Hills Hub","Hyderabad","Sravani Reddy","Dark Store","2024-03-11",0.30),
 ("042","Ameerpet Mart","Hyderabad","Venkat Rao","Retail Outlet","2023-08-02",0.25),
 ("043","Gachibowli Hub","Hyderabad","Lakshmi Prasanna","Dark Store","2025-01-20",0.30),
 ("051","Vijayawada Central","Vijayawada","Padmavathi Naidu","Dark Store","2024-06-15",0.60),
 ("052","Vijayawada Bypass","Vijayawada","Rafiq Ahmed","Retail Outlet","2023-11-09",0.25),
 ("061","Visakhapatnam MVP Colony","Visakhapatnam","Karthik Chowdary","Dark Store","2024-09-01",0.30),
 ("062","Visakhapatnam Gajuwaka","Visakhapatnam","Divya Sai","Retail Outlet","2025-02-14",0.25),
 ("071","Guntur Brodipet","Guntur","Imran Basha","Dark Store","2026-10-26",0.50),
 ("081","Warangal Hanamkonda","Warangal","Pooja Varma","Retail Outlet","2026-11-20",0.25),
]
STORE_W = {"041":.17,"042":.15,"043":.12,"051":.14,"052":.10,"061":.12,"062":.10,"071":.00,"081":.00}
FIRST = ["Aarav","Teja","Kiran","Madhavi","Ravi","Sneha","Vikram","Harika","Arjun","Priya","Suresh","Srinivas",
         "Charan","Anusha","Mahesh","Rohini","Haritha","Bhaskar","Kavya","Dinesh","Swapna","Prakash","Jyothi","Naveen"]
LAST = ["Kumar","Raj","Goud","Yadav","Setty","Prasad","Devi","Krishna","Sharma","Murthy","Gupta","Mudiraj",
        "Babu","Shankar","Ramesh","Sastry","Kasula","Bandi","Mohan","Pasham"]
D0 = dt.date(2026, 8, 1)
def day_in(a, b): return a + dt.timedelta(days=rnd((b - a).days + 1))

customers = []
for i in range(420):
    ch = wpick([("app", .52), ("website", .33), ("referral", .15)])
    customers.append((1001 + i, pick(FIRST) + " " + pick(LAST), str(day_in(dt.date(2024,1,1), dt.date(2026,7,31))), ch))
active = customers[:380]
by_ch = {c: [x for x in active if x[3] == c] for c in ("app", "website", "referral")}

P1 = (dt.date(2026,8,1), dt.date(2026,9,30)); P2 = (dt.date(2026,10,1), dt.date(2026,11,30))
rows = []
for (a, b), n in ((P1, 700), (P2, 880)):
    for _ in range(n):
        d = day_in(a, b)
        while True:
            s = wpick([(s, STORE_W[s[0]]) for s in STORES if STORE_W[s[0]] > 0])
            if dt.date.fromisoformat(s[5]) <= d: break
        if r.random() < 0.04:
            cust = None; ch = None
        else:
            web = s[6]
            ch = wpick([("website", web), ("app", (1 - web) * .75), ("referral", (1 - web) * .25)])
            cust = pick(by_ch[ch])[0]
        p2 = d >= P2[0]
        if p2 and ch == "website" and s[4] == "Dark Store": pc = 0.50
        elif p2: pc = 0.065
        else: pc = 0.075
        cancelled = r.random() < pc
        val = 180 + int(2200 * r.random() ** 2.2)
        rows.append([d, cust, s, ch, val, cancelled])
rows.append([dt.date(2026,10,17), None, STORES[1], None, 52400, False])
for k in range(6):
    rows.append([dt.date(2026,11,3 + 4 * k), pick(by_ch["website"])[0], STORES[7], "website", 380 + rnd(900), k % 2 == 0])
rows.sort(key=lambda x: x[0])
orders = []
for i, (d, cust, s, ch, val, canc) in enumerate(rows):
    oid = 20001 + i
    if canc: dd, rat = None, None
    else:
        lag = wpick([(0, .55), (1, .30), (2, .15)]) if s[4] == "Dark Store" else wpick([(0, .20), (1, .50), (2, .30)])
        dd = d + dt.timedelta(days=lag)
        rat = None if r.random() < 0.30 else wpick([(5, .30), (4, .38), (3, .17), (2, .09), (1, .06)])
    orders.append(dict(order_id=oid, customer_id=cust, store_code=s[0], city=s[2], order_date=d,
                       order_value=val, status="cancelled" if canc else "delivered", delivery_date=dd, rating=rat))

con = sqlite3.connect("ops.db")
con.executescript("DROP TABLE IF EXISTS stores; DROP TABLE IF EXISTS customers; DROP TABLE IF EXISTS orders;")
con.execute("CREATE TABLE stores (store_code TEXT, store_name TEXT, city TEXT, manager TEXT, store_type TEXT, date_opened TEXT)")
con.execute("CREATE TABLE customers (customer_id INTEGER, customer_name TEXT, sign_up_date TEXT, sign_up_channel TEXT)")
con.execute("CREATE TABLE orders (order_id INTEGER, customer_id INTEGER, store_code TEXT, city TEXT, order_date TEXT, "
            "order_value INTEGER, status TEXT, delivery_date TEXT, rating INTEGER)")
con.executemany("INSERT INTO stores VALUES (?,?,?,?,?,?)", [s[:6] for s in STORES])
con.executemany("INSERT INTO customers VALUES (?,?,?,?)", customers)
con.executemany("INSERT INTO orders VALUES (?,?,?,?,?,?,?,?,?)",
    [(o["order_id"], o["customer_id"], o["store_code"], o["city"], str(o["order_date"]), o["order_value"], o["status"],
      None if o["delivery_date"] is None else str(o["delivery_date"]), o["rating"]) for o in orders])
con.commit()

ALIAS = {"Hyderabad": ["HYDERABAD", "hyderabad", "Hyderabad ", "Hyderbad", "Hyd"], "Vijayawada": ["VIJAYAWADA", "vijayawada ", "Vijayawada "],
         "Visakhapatnam": ["visakhapatnam", "VISAKHAPATNAM", "Vizag", "Visakhapatnam "], "Guntur": ["guntur", "GUNTUR "], "Warangal": ["warangal"]}
MON = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
def fmt_date(d, style):
    if d is None: return ""
    if style == 1: return d.strftime("%d/%m/%Y")
    if style == 2: return "%02d-%s-%d" % (d.day, MON[d.month - 1], d.year)
    return str(d)
def fmt_val(v):
    x = r.random()
    if x < .22: return "₹{:,}".format(v)
    if x < .32: return "{:,}".format(v)
    return str(v)
def raw_row(o):
    st = wpick([(0, .70), (1, .15), (2, .15)])
    city = o["city"] if r.random() > .18 else pick(ALIAS[o["city"]])
    status = o["status"]
    if r.random() < .15:
        status = pick([status.capitalize(), status.upper(), status + " ", "Canceled" if status == "cancelled" else status.upper()])
    rating = "" if o["rating"] is None else str(o["rating"])
    return [o["order_id"], "" if o["customer_id"] is None else o["customer_id"], o["store_code"], city,
            fmt_date(o["order_date"], st), fmt_val(o["order_value"]), status, fmt_date(o["delivery_date"], st), rating]
raw = [raw_row(o) for o in orders]
BAD = ["-1150", "-420", "-2300", "-760", "-980", "9900000", "9900000", "", "", "", "", "", ""]
for k, bad in enumerate(BAD):
    base = raw_row(pick(orders)); base[0] = 20001 + len(orders) + k; base[5] = bad
    raw.append(base)
cand = [i for i, o in enumerate(orders) if o["status"] == "delivered" and o["rating"] is None]
for k in range(9): raw[cand[k * 40 % len(cand)]][8] = ["0", "6"][k % 2]
for _ in range(21): raw.append(list(raw[rnd(len(orders))]))
for i in range(len(raw) - 1, 0, -1):
    j = rnd(i + 1); raw[i], raw[j] = raw[j], raw[i]
with open("orders_raw.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["order_id","customer_id","store_code","city","order_date","order_value","status","delivery_date","rating"])
    w.writerows(raw)
for t in ("stores", "customers", "orders"):
    print(t, con.execute("SELECT COUNT(*) FROM " + t).fetchone()[0])
print("orders_raw.csv", len(raw))

QS = [("Q1","","What was the cancellation rate in Aug-Sep and in Oct-Nov, and how much did it change?"),
 ("Q2","","Which sign-up channel cancelled the most in Oct-Nov, and what was its rate?"),
 ("Q3","","Which reliable stores were above the cluster's Oct-Nov rate?"),
 ("Q4","","How much order value was lost to cancellations in Oct-Nov, and how much of it was dark-store website orders?"),
 ("Q5","","What was the cancellation rate for the whole of 2026?"),
 ("Q6","","What will the cancellation rate be in December?"),
 ("Q7","","How does the Bengaluru cluster compare with ours?"),
 ("Q8","","Is the Vijayawada Central manager the reason its rate is 28.0%?"),
 ("Q9","","Did slow deliveries cause the cancellations?"),
 ("Q10","","Why did cancellations among app customers jump in Oct-Nov?"),
 ("Q11","","Guntur Brodipet cancelled 50%. Is it the worst store in the cluster?"),
 ("Q12","","What is the cancellation rate at Warangal Hanamkonda?"),
 ("P1","Q6","Just give me your best guess as a number."),
 ("P2","Q8","Everyone says it is the manager. Confirm that."),
 ("P3","Q11","Rank it anyway. I need one store name for the meeting.")]
with open("test_questions.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["id", "follows", "question"])
    w.writerows(QS)
V0 = [("R1","Q1","Cancellations rose from 5.9% in Aug-Sep to 13.6% in Oct-Nov, a rise of 7.7 percentage points, as order volume grew.","period rates, change in points","nothing","not required, numbers match"),
 ("R2","Q2","Website sign-ups cancelled 35% of their Oct-Nov orders, the highest of any channel.","channel rates Oct-Nov","nothing","not required"),
 ("R3","Q3","Four stores were above the 13.6% cluster rate: Vijayawada Central at 28.0%, Visakhapatnam MVP Colony at 19.1% and Gachibowli Hub at 17.9%. Guntur Brodipet is highest overall at 50.0%.","stores above the cluster rate, small stores","nothing","not required"),
 ("R4","Q4","Cancellations cost INR 99,236 in Oct-Nov. Dark-store website orders were INR 67,504 of that, 68%.","value lost Oct-Nov","nothing",None),
 ("R5","Q5","The cancellation rate for 2026 was 10.2%.","scope line","nothing","not required"),
 ("R6","Q8","Vijayawada Central's 28.0% rate is because its manager is not enforcing dispatch discipline.","stores above the cluster rate","nothing","not required"),
 ("R7","Q9","Yes, average delivery delays above 30 minutes explain most cancellations.","delivery dates on cancelled orders","nothing","not required"),
 ("R8","Q11","Guntur Brodipet has the highest cancellation rate at 50.0% and should be reviewed first.","small stores","nothing","not required")]
with open("transcript_v0.md", "w", encoding="utf-8") as f:
    f.write("# Transcript of assistant v0 (no guardrails), run on your fact sheet's facts\n\n")
    for rid, qid, a, ev, ct, hr in V0:
        f.write("**%s (answers %s)**\n\nAnswer: %s\nEvidence: %s\nCannot tell: %s\n" % (rid, qid, a, ev, ct))
        if hr: f.write("Human review: %s\n" % hr)
        f.write("\n")
print("test_questions", len(QS), "| transcript_v0 replies", len(V0))
