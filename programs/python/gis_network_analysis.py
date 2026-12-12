# Course: CSC482 Geographical Information System
# Unit 5: Vector data analysis - network analysis
# A small road network of Kathmandu valley junctions with travel times:
# Dijkstra shortest path, closest facility (nearest hospital by travel
# time), a service area (all junctions reachable within 15 minutes) and
# the effect of a road closure on the route.
# Run: python3 gis_network_analysis.py

import heapq

ROADS = [  # (from, to, km, km/h)
    ("Ratnapark", "Thapathali", 2.0, 25), ("Ratnapark", "Lainchaur", 1.5, 20),
    ("Ratnapark", "Maitighar", 1.8, 25), ("Thapathali", "Kupondole", 1.2, 25),
    ("Maitighar", "Baneshwor", 2.0, 30), ("Baneshwor", "Koteshwor", 2.5, 35),
    ("Kupondole", "Jawalakhel", 1.8, 25), ("Jawalakhel", "Ekantakuna", 1.5, 25),
    ("Lainchaur", "Balaju", 2.5, 30), ("Balaju", "Kalanki", 4.0, 35),
    ("Kalanki", "Ekantakuna", 5.5, 35), ("Koteshwor", "Gwarko", 2.0, 30),
    ("Gwarko", "Ekantakuna", 3.0, 30), ("Maitighar", "Thapathali", 1.0, 20),
    ("Lainchaur", "Maharajgunj", 2.5, 25), ("Baneshwor", "Thapathali", 2.2, 25),
]
HOSPITALS = {"Maharajgunj": "Teaching Hospital", "Thapathali": "Maternity Hospital",
             "Gwarko": "B&B Hospital", "Kalanki": "Kalanki clinic"}


def graph(closed=()):
    g = {}
    for a, b, km, kmh in ROADS:
        if (a, b) in closed or (b, a) in closed:
            continue
        minutes = km / kmh * 60
        g.setdefault(a, []).append((b, minutes))
        g.setdefault(b, []).append((a, minutes))
    return g


def dijkstra(g, src):
    dist, prev, pq = {src: 0.0}, {}, [(0.0, src)]
    while pq:
        d, u = heapq.heappop(pq)
        if d > dist[u]:
            continue
        for v, w in g.get(u, []):
            if d + w < dist.get(v, float("inf")):
                dist[v], prev[v] = d + w, u
                heapq.heappush(pq, (d + w, v))
    return dist, prev


def path(prev, src, dst):
    p = [dst]
    while p[-1] != src:
        p.append(prev[p[-1]])
    return p[::-1]


if __name__ == "__main__":
    g = graph()
    dist, prev = dijkstra(g, "Kalanki")
    print("shortest route Kalanki -> Koteshwor:",
          " -> ".join(path(prev, "Kalanki", "Koteshwor")), f"({dist['Koteshwor']:.1f} min)")

    incident = "Baneshwor"
    d, p = dijkstra(g, incident)
    best = min(HOSPITALS, key=lambda h: d[h])
    print(f"\nclosest facility from {incident}:")
    for h in sorted(HOSPITALS, key=lambda h: d[h]):
        print(f"  {HOSPITALS[h]:20} at {h:12} {d[h]:5.1f} min {'<- nearest' if h == best else ''}")
    print("  route:", " -> ".join(path(p, incident, best)))

    d, _ = dijkstra(g, "Thapathali")
    print("\n15-minute service area of the Maternity Hospital (Thapathali):")
    for node in sorted(d, key=d.get):
        print(f"  {node:12} {d[node]:5.1f} min {'IN' if d[node] <= 15 else 'out'}")

    g2 = graph(closed={("Kalanki", "Ekantakuna")})
    d2, p2 = dijkstra(g2, "Kalanki")
    print("\nwith Kalanki-Ekantakuna closed, Kalanki -> Koteshwor:",
          " -> ".join(path(p2, "Kalanki", "Koteshwor")), f"({d2['Koteshwor']:.1f} min)")
