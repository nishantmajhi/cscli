# Course: CSC410 Data Warehousing and Data Mining
# Unit 9: Web mining - web usage mining from a server log
# Parses access-log lines, cleans them (drop images, bots, errors),
# identifies users by IP and splits sessions at 30 minutes of inactivity,
# then reports page popularity, entry/exit pages and frequent navigation
# paths (sequential 2- and 3-page patterns).
# Run: python3 dm_web_usage_mining.py

import re
from collections import Counter
from datetime import datetime, timedelta

LOG = """\
10.0.0.1 - - [10/Mar/2024:10:00:01 +0545] "GET /index.html HTTP/1.1" 200 5120
10.0.0.1 - - [10/Mar/2024:10:00:02 +0545] "GET /logo.png HTTP/1.1" 200 900
10.0.0.1 - - [10/Mar/2024:10:01:10 +0545] "GET /courses.html HTTP/1.1" 200 4100
10.0.0.1 - - [10/Mar/2024:10:03:45 +0545] "GET /csit.html HTTP/1.1" 200 3900
10.0.0.2 - - [10/Mar/2024:10:05:00 +0545] "GET /index.html HTTP/1.1" 200 5120
10.0.0.2 - - [10/Mar/2024:10:05:40 +0545] "GET /notice.html HTTP/1.1" 200 2200
10.0.0.3 - - [10/Mar/2024:10:06:00 +0545] "GET /robots.txt HTTP/1.1" 200 120 "bot"
10.0.0.2 - - [10/Mar/2024:10:07:15 +0545] "GET /result.html HTTP/1.1" 404 0
10.0.0.1 - - [10/Mar/2024:11:20:00 +0545] "GET /index.html HTTP/1.1" 200 5120
10.0.0.1 - - [10/Mar/2024:11:21:30 +0545] "GET /notice.html HTTP/1.1" 200 2200
10.0.0.4 - - [10/Mar/2024:11:30:00 +0545] "GET /index.html HTTP/1.1" 200 5120
10.0.0.4 - - [10/Mar/2024:11:30:50 +0545] "GET /courses.html HTTP/1.1" 200 4100
10.0.0.4 - - [10/Mar/2024:11:32:00 +0545] "GET /csit.html HTTP/1.1" 200 3900
10.0.0.4 - - [10/Mar/2024:11:35:00 +0545] "GET /admission.html HTTP/1.1" 200 3000
10.0.0.5 - - [10/Mar/2024:12:00:00 +0545] "GET /courses.html HTTP/1.1" 200 4100
10.0.0.5 - - [10/Mar/2024:12:02:00 +0545] "GET /csit.html HTTP/1.1" 200 3900
10.0.0.5 - - [10/Mar/2024:12:04:00 +0545] "GET /admission.html HTTP/1.1" 200 3000
"""
LINE = re.compile(r'(\S+) \S+ \S+ \[([^\]]+)\] "GET (\S+) [^"]+" (\d{3}) \d+(.*)')
TIMEOUT = timedelta(minutes=30)


def parse(log):
    for line in log.splitlines():
        m = LINE.match(line)
        if not m:
            continue
        ip, ts, page, status, rest = m.groups()
        if not page.endswith(".html") or status != "200" or "bot" in rest:
            continue                                  # data cleaning
        yield ip, datetime.strptime(ts, "%d/%b/%Y:%H:%M:%S %z"), page


def sessionize(hits):
    sessions, last = [], {}
    for ip, t, page in sorted(hits, key=lambda h: (h[0], h[1])):
        if ip not in last or t - last[ip][0] > TIMEOUT:
            sessions.append((ip, []))
            last[ip] = (t, len(sessions) - 1)
        sessions[last[ip][1]][1].append(page)
        last[ip] = (t, last[ip][1])
    return sessions


if __name__ == "__main__":
    hits = list(parse(LOG))
    print(f"{len(LOG.splitlines())} log lines -> {len(hits)} page views after cleaning")
    sessions = sessionize(hits)
    print(f"\n{len(sessions)} sessions (30-minute timeout):")
    for ip, pages in sessions:
        print(f"   {ip}: " + " -> ".join(p.replace(".html", "") for p in pages))
    print("\nPage popularity:", Counter(p for _, _, p in hits).most_common())
    print("Entry pages:", Counter(s[0] for _, s in sessions).most_common())
    print("Exit pages :", Counter(s[-1] for _, s in sessions).most_common())
    for n in (2, 3):
        paths = Counter(tuple(s[i:i + n]) for _, s in sessions for i in range(len(s) - n + 1))
        print(f"Frequent {n}-page paths (support >= 2):")
        for p, c in paths.most_common():
            if c >= 2:
                print(f"   {' -> '.join(x.replace('.html', '') for x in p)}  ({c} sessions)")
