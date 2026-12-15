import random, json, datetime as dt
R = random.Random(2026)
OUT = "02_seed.sql"

customers = [
 ("Andi Pratama","REGULAR"),("Siti Rahma","SILVER"),("Budi Santoso","REGULAR"),("Dewi Lestari","GOLD"),
 ("Rizky Maulana","REGULAR"),("Putri Anggraini","SILVER"),("Fajar Nugroho","REGULAR"),("Nadia Safira","REGULAR"),
 ("Agus Setiawan","REGULAR"),("Maya Kusuma","SILVER"),("Hendra Wijaya","REGULAR"),("Laras Ayu","REGULAR")]
branches = [
 (1,"MejaKita Kemang","Jakarta Selatan","Jl. Kemang Raya No. 10","02100000001","10:00","23:00"),
 (2,"MejaKita Dago","Bandung","Jl. Ir. H. Juanda No. 25","02200000002","10:00","23:00"),
 (3,"MejaKita BSD","Tangerang Selatan","Jl. Pahlawan Seribu No. 5","02100000003","10:00","23:00")]
caps = [(2,"INDOOR"),(2,"OUTDOOR"),(4,"INDOOR"),(6,"OUTDOOR"),(8,"VIP")]
slots = [(1,"Makan Siang 1","11:00","13:00"),(2,"Makan Siang 2","13:00","15:00"),
         (3,"Makan Malam 1","17:00","19:00"),(4,"Makan Malam 2","19:00","21:00"),(5,"Makan Malam 3","21:00","23:00")]
cats = [(1,"Appetizer"),(2,"Makanan Utama"),(3,"Minuman"),(4,"Dessert"),(5,"Paket Keluarga")]
menu = [
 (1,"Lumpia Semarang",28000),(1,"Tahu Crispy",22000),(1,"Salad Gado-Gado",30000),(1,"Sup Asparagus Kepiting",38000),
 (2,"Nasi Goreng Kampung",42000),(2,"Ayam Bakar Taliwang",58000),(2,"Rendang Daging Sapi",68000),
 (2,"Ikan Bakar Jimbaran",75000),(2,"Sate Ayam Madura",45000),(2,"Gurame Asam Manis",85000),
 (3,"Es Teh Manis",12000),(3,"Es Jeruk Segar",18000),(3,"Kopi Susu Aren",25000),(3,"Jus Alpukat",24000),(3,"Wedang Jahe",15000),
 (4,"Es Cendol Durian",32000),(4,"Pisang Goreng Keju",24000),(4,"Klepon Cake",28000),
 (5,"Paket Keluarga A (4 orang)",280000),(5,"Paket Keluarga B (6 orang)",420000)]
menu_ids = {i+1:m for i,m in enumerate(menu)}

tables=[]  # (id,branch,no,cap,area)
tid=0
for b in (1,2,3):
    for n,(c,a) in enumerate(caps,1):
        tid+=1; tables.append((tid,b,f"T{n:02d}",c,a))
unbooked = {4,13}          # meja yang sengaja tidak pernah dipesan (untuk Q7)

TODAY = dt.date(2026,12,9)
def gen_dates():
    ds=[]
    d=dt.date(2026,11,2)
    while d<=dt.date(2027,1,15):
        ds.append(d); d+=dt.timedelta(days=1)
    return ds
dates=gen_dates()
weights=[5,6,3,6,2,4,2,2,3,4,2,2]  # preferensi pelanggan (indeks 0..11)

res=[]; used=set()
while len(res)<34:
    t=R.choice([x for x in tables if x[0] not in unbooked])
    past=[x for x in dates if x<TODAY]; fut=[x for x in dates if x>=TODAY]
    d=R.choice(past) if R.random()<0.5 else R.choice(fut); s=R.choice([1,2,3,4,4,4,5])
    if (t[0],d,s) in used: continue
    used.add((t[0],d,s))
    party=R.randint(max(1,t[3]-3),t[3])
    c=R.choices(range(1,13),weights=weights)[0]
    if d<TODAY:
        st=R.choices(["COMPLETED","CANCELLED","NO_SHOW"],[75,15,10])[0]
    else:
        st=R.choices(["CONFIRMED","PENDING","CANCELLED"],[55,35,10])[0]
    res.append(dict(c=c,t=t[0],s=s,d=d,party=party,st=st))
res.sort(key=lambda r:(r["d"],r["s"],r["t"]))
for i,r in enumerate(res,1): r["id"]=i
notes=["Ulang tahun","Dekat jendela","Kursi bayi","Tanpa kacang","Meeting keluarga","Anniversary",None,None,None,None,None,None]
for r in res: r["note"]=R.choice(notes)

# pre-order
items=[]; ptotal={}
for r in res:
    if r["st"]=="CANCELLED" and R.random()<0.7: continue
    if R.random()<0.35: continue
    pool=[m for m in menu_ids if not (m>=19 and r["party"]<4)]
    k=R.randint(2,4)
    chosen=R.sample(pool,k)
    tot=0
    for m in chosen:
        q=R.randint(1,min(4,max(1,r["party"])))
        price=menu_ids[m][2]
        items.append((r["id"],m,q,price)); tot+=q*price
    ptotal[r["id"]]=tot

pays=[]
methods=["CASH","CARD","QRIS","TRANSFER"]
slot_start={1:"11:00",2:"13:00",3:"17:00",4:"19:00",5:"21:00"}
failed_done=False
for r in res:
    base=ptotal.get(r["id"],0) or r["party"]*85000
    ts=lambda d,h: f"{d.isoformat()} {h}:00"
    if r["st"]=="COMPLETED":
        pays.append((r["id"],base,"FULL",R.choice(methods),"PAID",ts(r["d"],slot_start[r["s"]])))
    elif r["st"]=="CONFIRMED" and r["id"] in ptotal:
        dep=int(round(base*0.3/1000.0))*1000
        pays.append((r["id"],dep,"DEPOSIT",R.choice(["QRIS","TRANSFER","CARD"]),"PAID",ts(r["d"]-dt.timedelta(days=3),"10:30")))
    elif r["st"]=="NO_SHOW":
        pays.append((r["id"],100000,"DEPOSIT",R.choice(["QRIS","TRANSFER"]),"PAID",ts(r["d"]-dt.timedelta(days=2),"09:15")))
    elif r["st"]=="CANCELLED" and r["id"] in ptotal and R.random()<0.6:
        dep=int(round(base*0.3/1000.0))*1000
        pays.append((r["id"],dep,"DEPOSIT",R.choice(["QRIS","TRANSFER"]),"REFUNDED",ts(r["d"]-dt.timedelta(days=4),"14:00")))
    elif r["st"]=="PENDING" and not failed_done:
        pays.append((r["id"],150000,"DEPOSIT","CARD","FAILED",ts(r["d"]-dt.timedelta(days=5),"16:45"))); failed_done=True

# ---- validasi integritas di sisi Python ----
tmap={t[0]:t for t in tables}
active=set()
for r in res:
    assert r["party"]<=tmap[r["t"]][3]
    if r["st"] not in ("CANCELLED","NO_SHOW"):
        k=(r["t"],r["s"],r["d"]); assert k not in active; active.add(k)
for r in res:
    pass

def q(s): return "'"+s.replace("'","''")+"'"
L=[]
w=L.append
w("""-- =====================================================================
-- INF209 Basis Data - UAS 2025/2026 Genap | Proyek MejaKita (Reservasi Restoran)
-- File : 02_seed.sql  (D04 - Seed data / data uji SINTETIS)
-- Seluruh data bersifat fiktif (tidak ada data pribadi nyata).
-- Hasil generate deterministik (seed=2026) lalu divalidasi: kapasitas meja
-- dan bentrok jadwal sudah diperiksa sebelum dituliskan ke skrip ini.
-- =====================================================================
SET DEFINE OFF
PROMPT === Seed: BRANCH ===""")
for b in branches:
    w(f"INSERT INTO branch (branch_id, branch_name, city, address, phone, open_time, close_time) VALUES ({b[0]}, {q(b[1])}, {q(b[2])}, {q(b[3])}, {q(b[4])}, {q(b[5])}, {q(b[6])});")
w("PROMPT === Seed: TIME_SLOT ===")
for s in slots:
    w(f"INSERT INTO time_slot (slot_id, slot_label, start_time, end_time) VALUES ({s[0]}, {q(s[1])}, {q(s[2])}, {q(s[3])});")
w("PROMPT === Seed: DINING_TABLE ===")
for t in tables:
    w(f"INSERT INTO dining_table (table_id, branch_id, table_no, capacity, area, is_active) VALUES ({t[0]}, {t[1]}, {q(t[2])}, {t[3]}, {q(t[4])}, 'Y');")
w("PROMPT === Seed: CUSTOMER ===")
for i,(n,tier) in enumerate(customers,1):
    email=n.lower().replace(" ",".")+"@example.com"
    phone=f"0812000{i:05d}"
    cd=dt.date(2026,9,1)+dt.timedelta(days=i*3)
    w(f"INSERT INTO customer (customer_id, full_name, email, phone, loyalty_tier, created_at) VALUES ({i}, {q(n)}, {q(email)}, {q(phone)}, {q(tier)}, DATE '{cd.isoformat()}');")
w("PROMPT === Seed: MENU_CATEGORY ===")
for c in cats:
    w(f"INSERT INTO menu_category (category_id, category_name) VALUES ({c[0]}, {q(c[1])});")
w("PROMPT === Seed: MENU_ITEM ===")
for i,m in menu_ids.items():
    w(f"INSERT INTO menu_item (menu_id, category_id, item_name, price, is_available) VALUES ({i}, {m[0]}, {q(m[1])}, {m[2]}, 'Y');")
w("PROMPT === Seed: RESERVATION ===")
for r in res:
    created=r["d"]-dt.timedelta(days=R.randint(2,9))
    note="NULL" if r["note"] is None else q(r["note"])
    w(f"INSERT INTO reservation (reservation_id, customer_id, table_id, slot_id, reservation_date, party_size, status, special_request, created_at) VALUES ({r['id']}, {r['c']}, {r['t']}, {r['s']}, DATE '{r['d'].isoformat()}', {r['party']}, {q(r['st'])}, {note}, TIMESTAMP '{created.isoformat()} 10:00:00');")
w("PROMPT === Seed: RESERVATION_ITEM ===")
for it in items:
    w(f"INSERT INTO reservation_item (reservation_id, menu_id, quantity, unit_price) VALUES ({it[0]}, {it[1]}, {it[2]}, {it[3]});")
w("PROMPT === Seed: PAYMENT ===")
for p in pays:
    w(f"INSERT INTO payment (reservation_id, amount, payment_type, method, payment_status, paid_at) VALUES ({p[0]}, {p[1]}, {q(p[2])}, {q(p[3])}, {q(p[4])}, TIMESTAMP '{p[5]}');")
w("COMMIT;")
w("""
PROMPT === Verifikasi jumlah baris seed ===
SELECT 'BRANCH' AS tabel, COUNT(*) AS jumlah FROM branch
UNION ALL SELECT 'TIME_SLOT', COUNT(*) FROM time_slot
UNION ALL SELECT 'DINING_TABLE', COUNT(*) FROM dining_table
UNION ALL SELECT 'CUSTOMER', COUNT(*) FROM customer
UNION ALL SELECT 'MENU_CATEGORY', COUNT(*) FROM menu_category
UNION ALL SELECT 'MENU_ITEM', COUNT(*) FROM menu_item
UNION ALL SELECT 'RESERVATION', COUNT(*) FROM reservation
UNION ALL SELECT 'RESERVATION_ITEM', COUNT(*) FROM reservation_item
UNION ALL SELECT 'PAYMENT', COUNT(*) FROM payment;
""")
open(OUT,"w").write("\n".join(L)+"\n")

from collections import Counter
stats=dict(customers=len(customers),branches=len(branches),tables=len(tables),slots=len(slots),cats=len(cats),menu=len(menu),
 reservations=len(res),items=len(items),payments=len(pays),
 status=Counter(r["st"] for r in res),
 paid_total=sum(p[1] for p in pays if p[4]=="PAID"),
 pay_status=Counter(p[4] for p in pays))
print(stats)
# expected hasil beberapa query bisnis (dipakai di dokumen)
bybranch=Counter()
for r in res:
    if r["st"] in("COMPLETED","CONFIRMED"): bybranch[tmap[r["t"]][1]]+=1
print("aktif/selesai per cabang",dict(bybranch))
byslot=Counter(r["s"] for r in res if r["st"]!="CANCELLED")
print("slot populer",byslot.most_common())
upc=[r for r in res if r["st"] in("PENDING","CONFIRMED")]
print("upcoming",len(upc))
json.dump(dict(res=[{**r,"d":r["d"].isoformat()} for r in res],pays=pays,items=items),open("seed.json","w"),default=str)
