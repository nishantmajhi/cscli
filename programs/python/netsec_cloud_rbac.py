# Course: CSC416 Network Security
# Unit 8: Cloud security concepts - role-based access control (RBAC)
# Users get roles, roles get permissions (action on resource type), roles
# inherit from other roles, and tenants are isolated. Checks requests,
# enforces separation of duty (conflicting roles) and least privilege by
# listing permissions a user holds but never used.
# Run: python3 netsec_cloud_rbac.py

ROLES = {
    "viewer": {"perms": {("read", "vm"), ("read", "bucket")}, "inherits": []},
    "developer": {"perms": {("start", "vm"), ("stop", "vm"), ("write", "bucket")}, "inherits": ["viewer"]},
    "operator": {"perms": {("create", "vm"), ("delete", "vm"), ("snapshot", "disk")}, "inherits": ["developer"]},
    "billing": {"perms": {("read", "invoice"), ("pay", "invoice")}, "inherits": []},
    "auditor": {"perms": {("read", "audit_log")}, "inherits": ["viewer"]},
    "admin": {"perms": {("manage", "iam")}, "inherits": ["operator", "billing"]},
}
CONFLICTS = [("admin", "auditor"), ("billing", "auditor")]       # separation of duty
ASSIGN = {("sita", "tenantA"): ["developer"], ("ram", "tenantA"): ["operator"],
          ("gita", "tenantA"): ["auditor"], ("hari", "tenantB"): ["admin"]}
USAGE_LOG = {"ram": {("start", "vm"), ("read", "vm"), ("create", "vm")}}


def permissions(role, seen=None):
    seen = seen or set()
    if role in seen:
        return set()
    seen.add(role)
    perms = set(ROLES[role]["perms"])
    for parent in ROLES[role]["inherits"]:
        perms |= permissions(parent, seen)
    return perms


def check(user, tenant, action, rtype, res_tenant):
    if tenant != res_tenant:
        return "DENY (cross-tenant access)"
    roles = ASSIGN.get((user, tenant), [])
    for r in roles:
        if (action, rtype) in permissions(r):
            return f"ALLOW via role '{r}'"
    return "DENY (no role grants it)"


def assign(user, tenant, role):
    current = ASSIGN.setdefault((user, tenant), [])
    for a, b in CONFLICTS:
        if (role == a and b in current) or (role == b and a in current):
            return f"refused: {role} conflicts with {a if role == b else b} (separation of duty)"
    current.append(role)
    return "assigned"


if __name__ == "__main__":
    print("Effective permissions:")
    for r in ROLES:
        print(f"   {r:10} {sorted(f'{a}:{t}' for a, t in permissions(r))}")
    print("\nAccess checks:")
    for req in [("sita", "tenantA", "start", "vm", "tenantA"), ("sita", "tenantA", "delete", "vm", "tenantA"),
                ("ram", "tenantA", "delete", "vm", "tenantA"), ("gita", "tenantA", "read", "audit_log", "tenantA"),
                ("hari", "tenantB", "delete", "vm", "tenantA"), ("hari", "tenantB", "pay", "invoice", "tenantB")]:
        print(f"   {req[0]:5} {req[2]:7} {req[3]:10} in {req[4]}: {check(*req)}")
    print("\nRole assignment with separation of duty:")
    print("   give gita 'billing':", assign("gita", "tenantA", "billing"))
    print("   give sita 'billing':", assign("sita", "tenantA", "billing"))
    unused = permissions("operator") - USAGE_LOG["ram"]
    print(f"\nLeast privilege review for ram: {len(unused)} granted permissions never used:",
          sorted(f"{a}:{t}" for a, t in unused))
