"""
run_models.py - builds every Hooky table in layers:  base -> dim -> prep -> fct -> extract
Each .sql file in models/<layer>/ is ONE table (CREATE OR REPLACE), run in file-name order, so it can be re-run any time.

  base     raw data exactly as it comes from the dump (+ small typed lists from the client's workbook)
  dim      lookup tables (fiscal calendar, venues)
  prep     cleaning and transformations
  fct      facts and calculations (sales per week, revenue forecast)
  extract  final tables the report reads directly (no formulas needed in Excel)

Run (local DuckDB file):   python run_models.py --target hooky.duckdb
Run (MotherDuck):          put the token in motherduck_token.txt (next to this script, one line) or set MOTHERDUCK_TOKEN, then
                           python run_models.py --target md:hooky
Needs: pip install duckdb   |  Postgres running with the dump (host/port/pgdb/user/password below).
Optional: --only fct   (run one layer),  --from-layer prep  (run this layer and everything after it).
"""
import argparse, os, re, sys, time
import duckdb

ap = argparse.ArgumentParser()
ap.add_argument("--target", default="hooky.duckdb", help="local file, or md:<database> for MotherDuck")
ap.add_argument("--host", default="localhost"); ap.add_argument("--port", default="5432")
ap.add_argument("--pgdb", default="hooky");     ap.add_argument("--user", default="postgres")
ap.add_argument("--password", default="postgres123")
ap.add_argument("--pg-duckdb", default=None, help="(testing) use this DuckDB file instead of Postgres")
ap.add_argument("--only", default=None); ap.add_argument("--from-layer", default=None)
a = ap.parse_args()

LAYERS = ["base", "dim", "prep", "fct", "extract"]
here = os.path.dirname(os.path.abspath(__file__))
layers = [a.only] if a.only else LAYERS[LAYERS.index(a.from_layer):] if a.from_layer else LAYERS

if a.target.startswith("md:"):
    if not os.environ.get("MOTHERDUCK_TOKEN"):             # no environment variable: read the token from motherduck_token.txt
        tf = os.path.join(here, "motherduck_token.txt")
        if os.path.exists(tf): os.environ["MOTHERDUCK_TOKEN"] = open(tf).read().strip()
        else: sys.exit("No MotherDuck token. Put it in motherduck_token.txt (next to this script) or set MOTHERDUCK_TOKEN.")
    name = a.target[3:]
    con = duckdb.connect("md:")
    con.execute(f"CREATE DATABASE IF NOT EXISTS {name}")
    con.execute(f"USE {name}")
else:
    con = duckdb.connect(a.target)
for l in LAYERS: con.execute(f"CREATE SCHEMA IF NOT EXISTS {l}")

if "base" in layers:                                   # connect to the dump (only needed for base)
    if a.pg_duckdb:
        con.execute(f"ATTACH '{a.pg_duckdb}' AS pg (READ_ONLY)")
    else:
        con.execute("INSTALL postgres"); con.execute("LOAD postgres")
        con.execute(f"ATTACH 'dbname={a.pgdb} user={a.user} password={a.password} host={a.host} port={a.port}' AS pg (TYPE postgres, READ_ONLY)")

t0 = time.time()
for layer in layers:
    print(f"\n== {layer}")
    for f in sorted(os.listdir(os.path.join(here, "models", layer))):
        if not f.endswith(".sql"): continue
        sql = "\n".join(re.sub(r"--.*$", "", l) for l in open(os.path.join(here, "models", layer, f)).read().splitlines()).strip().rstrip(";")
        table = re.search(r"CREATE OR REPLACE TABLE (\S+)", sql).group(1)
        t = time.time()
        try:
            con.execute(sql)
        except Exception as e:
            sys.exit(f"\nFAILED: models/{layer}/{f}\n{e}")
        n = con.execute(f"SELECT count(*) FROM {table}").fetchone()[0]
        print(f"  {table:<48}{n:>12,} rows  ({time.time()-t:.1f}s)")

if "extract" in layers:
    print("\n== checks")
    for name, val in con.execute("""
        SELECT 'item lines (prep.prep_order_items)', count(*) FROM prep.prep_order_items
        UNION ALL SELECT 'venues', count(DISTINCT venue) FROM prep.prep_order_items
        UNION ALL SELECT 'net sales raw vs clean (diff, expect 0)', round(abs((SELECT sum(net_sales) FROM prep.prep_order_items) - (SELECT sum(net_sales) FROM prep.prep_order_items_clean)))
        UNION ALL SELECT 'full weeks', count(*) FROM prep.prep_full_weeks
        UNION ALL SELECT 'forecast rows (venue x week)', count(*) FROM fct.fct_venue_revenue_forecast
        UNION ALL SELECT 'top-50 rows (venue incl. All)', count(*) FROM extract.extract_top50_menu_item_forecast""").fetchall():
        print(f"  {name:<46}{val:>12,.0f}")
con.close()
print(f"\nDone in {time.time()-t0:.0f}s -> {a.target}")