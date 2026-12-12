# Course: CSC481 Introduction to Cloud Computing
# Unit 5: Multi-tenancy issues; SaaS and data security
# A SaaS application shares one SQLite database among tenants using a
# tenant_id column: every query goes through a tenant-scoped data access
# layer, so one tenant can never read another's rows. Also enforces
# per-tenant quotas (noisy neighbour protection) and shows the bug that a
# missing tenant filter would cause.
# Run: python3 cloud_multi_tenancy.py

import sqlite3


class TenantDB:
    QUOTA = {"free": 3, "pro": 100}

    def __init__(self):
        self.db = sqlite3.connect(":memory:")
        self.db.executescript("""
            CREATE TABLE tenants(id TEXT PRIMARY KEY, plan TEXT);
            CREATE TABLE invoices(id INTEGER PRIMARY KEY, tenant_id TEXT, customer TEXT, amount REAL);
            CREATE INDEX idx_tenant ON invoices(tenant_id);""")

    def add_tenant(self, tid, plan):
        self.db.execute("INSERT INTO tenants VALUES (?, ?)", (tid, plan))

    def scoped(self, tid):
        return Scoped(self, tid)


class Scoped:
    """Every statement is automatically restricted to one tenant."""
    def __init__(self, parent, tid):
        self.p, self.tid = parent, tid
        self.plan = parent.db.execute("SELECT plan FROM tenants WHERE id=?", (tid,)).fetchone()[0]

    def add_invoice(self, customer, amount):
        used = self.p.db.execute("SELECT COUNT(*) FROM invoices WHERE tenant_id=?",
                                 (self.tid,)).fetchone()[0]
        if used >= TenantDB.QUOTA[self.plan]:
            raise RuntimeError(f"quota exceeded for {self.tid} ({self.plan} plan: "
                               f"{TenantDB.QUOTA[self.plan]} invoices)")
        self.p.db.execute("INSERT INTO invoices(tenant_id, customer, amount) VALUES (?,?,?)",
                          (self.tid, customer, amount))

    def invoices(self, min_amount=0):
        return self.p.db.execute(
            "SELECT id, customer, amount FROM invoices WHERE tenant_id=? AND amount>=? ORDER BY id",
            (self.tid, min_amount)).fetchall()


if __name__ == "__main__":
    app = TenantDB()
    app.add_tenant("acme", "pro")
    app.add_tenant("bistro", "free")
    acme, bistro = app.scoped("acme"), app.scoped("bistro")
    for c, a in (("Ram", 1200), ("Sita", 300), ("Hari", 4500)):
        acme.add_invoice(c, a)
    for c, a in (("Gita", 80), ("Mohan", 45)):
        bistro.add_invoice(c, a)
    print("acme sees  :", acme.invoices())
    print("bistro sees:", bistro.invoices())
    print("acme invoices >= 1000:", acme.invoices(1000))
    try:
        bistro.add_invoice("Kiran", 60)
        bistro.add_invoice("Laxmi", 70)
    except RuntimeError as e:
        print("noisy-neighbour protection:", e)
    leaky = app.db.execute("SELECT tenant_id, customer FROM invoices WHERE amount > 50").fetchall()
    print("\nBUG demo - a query without the tenant filter leaks data across tenants:", leaky)
    rows = app.db.execute("SELECT tenant_id, COUNT(*), SUM(amount) FROM invoices "
                          "GROUP BY tenant_id").fetchall()
    print("provider's billing view (per tenant):", rows)
    app.db.close()
