# Course: CSC416 Network Security
# Unit 8: Cloud security risks and countermeasures - IAM policy evaluation
# Evaluates JSON identity policies like a cloud IAM engine: default deny,
# an explicit Deny always wins over Allow, wildcards in actions and
# resources, and conditions (source IP range, MFA present, time of day).
# Run: python3 netsec_cloud_iam_policy.py

import fnmatch
import ipaddress
import json

POLICIES = json.loads("""
[
 {"Sid": "ReadReports", "Effect": "Allow", "Action": ["storage:Get*", "storage:List*"],
  "Resource": "bucket/reports/*"},
 {"Sid": "WriteOwnFolder", "Effect": "Allow", "Action": "storage:Put*",
  "Resource": "bucket/reports/${user}/*"},
 {"Sid": "AdminWithMFA", "Effect": "Allow", "Action": "*", "Resource": "*",
  "Condition": {"Bool": {"mfa": true}, "IpRange": "202.70.64.0/24", "Group": "admins"}},
 {"Sid": "ProtectAuditLogs", "Effect": "Deny", "Action": ["storage:Delete*", "storage:Put*"],
  "Resource": "bucket/audit/*"},
 {"Sid": "OfficeHoursOnly", "Effect": "Deny", "Action": "compute:*", "Resource": "*",
  "Condition": {"HourNotBetween": [8, 18]}}
]
""")


def as_list(x):
    return x if isinstance(x, list) else [x]


def conditions_hold(cond, ctx):
    if not cond:
        return True
    if "Bool" in cond and any(ctx.get(k) != v for k, v in cond["Bool"].items()):
        return False
    if "IpRange" in cond and ipaddress.ip_address(ctx["ip"]) not in ipaddress.ip_network(cond["IpRange"]):
        return False
    if "Group" in cond and cond["Group"] not in ctx["groups"]:
        return False
    if "HourNotBetween" in cond:
        lo, hi = cond["HourNotBetween"]
        if lo <= ctx["hour"] < hi:
            return False
    return True


def evaluate(action, resource, ctx):
    allowed_by = None
    for st in POLICIES:
        res = [r.replace("${user}", ctx["user"]) for r in as_list(st["Resource"])]
        if not any(fnmatch.fnmatchcase(action, a) for a in as_list(st["Action"])):
            continue
        if not any(fnmatch.fnmatchcase(resource, r) for r in res):
            continue
        if not conditions_hold(st.get("Condition"), ctx):
            continue
        if st["Effect"] == "Deny":
            return f"DENY (explicit, {st['Sid']})"
        allowed_by = allowed_by or st["Sid"]
    return f"ALLOW ({allowed_by})" if allowed_by else "DENY (implicit default)"


if __name__ == "__main__":
    sita = {"user": "sita", "groups": ["staff"], "ip": "110.44.1.9", "mfa": False, "hour": 10}
    admin = {"user": "ram", "groups": ["admins"], "ip": "202.70.64.15", "mfa": True, "hour": 10}
    tests = [
        (sita, "storage:GetObject", "bucket/reports/q1.pdf"),
        (sita, "storage:PutObject", "bucket/reports/sita/draft.docx"),
        (sita, "storage:PutObject", "bucket/reports/ram/draft.docx"),
        (sita, "storage:DeleteObject", "bucket/reports/q1.pdf"),
        (admin, "storage:DeleteObject", "bucket/reports/q1.pdf"),
        (admin, "storage:DeleteObject", "bucket/audit/2024.log"),
        (dict(admin, mfa=False), "iam:CreateUser", "user/new"),
        (dict(admin, ip="8.8.8.8"), "iam:CreateUser", "user/new"),
        (admin, "compute:StartInstance", "vm/web1"),
        (dict(admin, hour=23), "compute:StartInstance", "vm/web1"),
    ]
    for ctx, action, resource in tests:
        note = f"mfa={ctx['mfa']} ip={ctx['ip']} hour={ctx['hour']}"
        print(f"{ctx['user']:4} {action:22} {resource:32} {note:36} -> {evaluate(action, resource, ctx)}")
