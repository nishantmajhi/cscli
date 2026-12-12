# Course: CSC416 Network Security
# Unit 8: Open-source IoT security - MQTT broker access control lists
# Implements topic matching with MQTT wildcards (+ one level, # all
# remaining levels) and an ACL like Mosquitto's: per-user read/write
# patterns with %u (username) and %c (client id) substitution, default deny.
# Checks publish/subscribe requests from devices, apps and an attacker.
# Run: python3 netsec_iot_mqtt_acl.py


ACL = {
    "sensor-%c": [("write", "farm/%c/telemetry/#"), ("read", "farm/%c/commands")],
    "dashboard": [("read", "farm/+/telemetry/#")],
    "operator": [("read", "farm/#"), ("write", "farm/+/commands")],
}
USERS = {"node7": "sensor-%c", "node9": "sensor-%c", "dash": "dashboard", "asha": "operator"}


def topic_matches(pattern, topic):
    p, t = pattern.split("/"), topic.split("/")
    for i, part in enumerate(p):
        if part == "#":
            return True                          # matches this level and below
        if i >= len(t) or (part != "+" and part != t[i]):
            return False
    return len(p) == len(t)


def allowed(user, client_id, access, topic):
    role = USERS.get(user)
    if role is None:
        return False
    for acc, pattern in ACL[role]:
        pattern = pattern.replace("%u", user).replace("%c", client_id)
        if acc == access and topic_matches(pattern, topic):
            return True
    return False


if __name__ == "__main__":
    print("Wildcard matching:")
    for pat, top in (("farm/+/telemetry/#", "farm/node7/telemetry/soil/moisture"),
                     ("farm/+/telemetry/#", "farm/node7/commands"),
                     ("farm/#", "farm"), ("farm/+", "farm/a/b")):
        print(f"   {pat:20} vs {top:36} -> {topic_matches(pat, top)}")
    print("\nACL decisions (default deny):")
    requests = [("node7", "node7", "write", "farm/node7/telemetry/temp"),
                ("node7", "node7", "write", "farm/node9/telemetry/temp"),
                ("node7", "node7", "read", "farm/node7/commands"),
                ("node9", "node7", "write", "farm/node7/telemetry/temp"),
                ("dash", "web1", "read", "farm/node9/telemetry/temp"),
                ("dash", "web1", "write", "farm/node9/commands"),
                ("asha", "phone", "write", "farm/node9/commands"),
                ("mallory", "x", "read", "farm/#")]
    for user, cid, acc, topic in requests:
        verdict = "ALLOW" if allowed(user, cid, acc, topic) else "DENY"
        print(f"   user {user:8} client {cid:6} {acc:5} {topic:30} -> {verdict}")
    print("\nnode9 using client id 'node7' gets node7's rights: bind client ids to"
          " certificates (TLS client auth) so they cannot be spoofed.")
