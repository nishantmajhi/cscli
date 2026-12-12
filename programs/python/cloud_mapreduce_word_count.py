# Course: CSC481 Introduction to Cloud Computing
# Unit 4: Cloud programming models - Map-Reduce programming
# A small Map-Reduce framework: input splits are mapped in parallel worker
# processes (multiprocessing), an optional combiner pre-aggregates map
# output, a partitioner shuffles keys to reducers, and reducers sum the
# counts. Runs the classic word count and shows the intermediate data.
# Run: python3 cloud_mapreduce_word_count.py

import re
import zlib
from collections import defaultdict
from multiprocessing import Pool

DOCUMENTS = [
    "cloud computing delivers computing as a service over the internet",
    "map reduce is a programming model for processing large data sets",
    "the map function emits key value pairs and the reduce function merges them",
    "hadoop and spark run map reduce jobs on clusters in the cloud",
    "a cloud provider offers infrastructure platform and software as a service",
    "data locality moves computation to the data instead of data to computation",
]
REDUCERS = 3


def mapper(split):
    """map(doc) -> [(word, 1), ...]"""
    return [(w, 1) for w in re.findall(r"[a-z]+", split.lower())]


def combiner(pairs):
    """Local reduce on the mapper's node: fewer pairs cross the network."""
    acc = defaultdict(int)
    for k, v in pairs:
        acc[k] += v
    return sorted(acc.items())


def partition(key):
    return zlib.crc32(key.encode()) % REDUCERS        # stable across processes


def reducer(item):
    key, values = item
    return key, sum(values)


def run_job(docs, use_combiner=True):
    with Pool(3) as pool:
        mapped = pool.map(mapper, docs)                       # map phase
        if use_combiner:
            mapped = pool.map(combiner, mapped)
        sent = sum(len(m) for m in mapped)
        buckets = [defaultdict(list) for _ in range(REDUCERS)]  # shuffle and sort
        for out in mapped:
            for k, v in out:
                buckets[partition(k)][k].append(v)
        results = []
        for r, b in enumerate(buckets):                        # reduce phase
            results.append(pool.map(reducer, sorted(b.items())))
    return results, sent


if __name__ == "__main__":
    print("map output of split 0:", mapper(DOCUMENTS[0])[:6], "...")
    plain, sent_plain = run_job(DOCUMENTS, use_combiner=False)
    results, sent = run_job(DOCUMENTS)
    print(f"pairs shuffled: {sent_plain} without combiner, {sent} with combiner\n")
    for r, out in enumerate(results):
        print(f"reducer {r}: {len(out)} keys, e.g. {out[:4]}")
    counts = dict(kv for out in results for kv in out)
    assert counts == dict(kv for out in plain for kv in out)
    print("\ntop words:")
    for w, c in sorted(counts.items(), key=lambda kv: (-kv[1], kv[0]))[:8]:
        print(f"  {w:12} {c}")
    print(f"total words: {sum(counts.values())}, distinct: {len(counts)}")
