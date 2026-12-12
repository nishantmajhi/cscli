# Course: CSC481 Introduction to Cloud Computing
# Unit 4: Enterprise batch processing using Map-Reduce
# Expresses typical enterprise batch jobs as map/reduce functions on a
# tiny in-process engine: total sales per region (aggregation), a
# reduce-side join of orders with customers, an inverted index, and a
# distributed sort (range partitioning) - printing each job's output.
# Run: python3 cloud_mapreduce_batch_processing.py

from collections import defaultdict

ORDERS = """o1,c1,laptop,1200
o2,c2,phone,650
o3,c1,mouse,25
o4,c3,monitor,300
o5,c4,phone,700
o6,c2,laptop,1150
o7,c5,keyboard,45
o8,c3,phone,620""".splitlines()
CUSTOMERS = """c1,Asha,Kathmandu
c2,Bikash,Pokhara
c3,Chandra,Kathmandu
c4,Dipa,Biratnagar
c5,Esha,Pokhara""".splitlines()


def map_reduce(records, mapper, reducer, partitions=1, partitioner=hash):
    groups = [defaultdict(list) for _ in range(partitions)]
    for rec in records:
        for k, v in mapper(rec):
            groups[partitioner(k) % partitions if partitions > 1 else 0][k].append(v)
    return [[out for k in sorted(g) for out in reducer(k, g[k])] for g in groups]


if __name__ == "__main__":
    city = {c.split(",")[0]: c.split(",")[2] for c in CUSTOMERS}

    # Job 1: sales per region (map-side lookup of the small table = broadcast join)
    def m1(line):
        _, cust, _, amount = line.split(",")
        yield city[cust], int(amount)
    out = map_reduce(ORDERS, m1, lambda k, vs: [(k, sum(vs), len(vs))])[0]
    print("Job 1 - sales per city (city, total, orders):")
    for row in out:
        print("  ", row)

    # Job 2: reduce-side join of the two data sets on customer id
    def m2(line):
        f = line.split(",")
        if f[0].startswith("o"):
            yield f[1], ("order", f[2], int(f[3]))
        else:
            yield f[0], ("cust", f[1])

    def r2(key, values):
        name = next(v[1] for v in values if v[0] == "cust")
        for v in values:
            if v[0] == "order":
                yield name, v[1], v[2]
    print("\nJob 2 - reduce-side join (customer, product, amount):")
    for row in map_reduce(ORDERS + CUSTOMERS, m2, r2)[0]:
        print("  ", row)

    # Job 3: inverted index product -> order ids
    def m3(line):
        oid, _, product, _ = line.split(",")
        yield product, oid
    print("\nJob 3 - inverted index:")
    for row in map_reduce(ORDERS, m3, lambda k, vs: [(k, sorted(vs))])[0]:
        print("  ", row)

    # Job 4: distributed sort by amount with range partitioning (TeraSort idea)
    def m4(line):
        oid, _, _, amount = line.split(",")
        yield int(amount), oid
    bounds = lambda k: 0 if k < 100 else 1 if k < 700 else 2     # sampled split points
    parts = map_reduce(ORDERS, m4, lambda k, vs: [(k, v) for v in vs], 3, bounds)
    print("\nJob 4 - distributed sort, 3 range partitions (concatenation is sorted):")
    for i, p in enumerate(parts):
        print(f"   partition {i}: {p}")
    flat = [x for p in parts for x in p]
    print("   globally sorted:", flat == sorted(flat))
