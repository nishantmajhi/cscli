# Course: CSC481 Introduction to Cloud Computing
# Unit 1: Cloud storage - an S3-like object store
# An in-memory object store with buckets, keys, metadata, MD5 ETags,
# versioning, prefix/delimiter listing (folders), multipart upload (ETag of
# part ETags) and simple bucket policies (public-read vs private).
# Run: python3 cloud_object_storage.py

import hashlib


class ObjectStore:
    def __init__(self):
        self.buckets = {}

    def create_bucket(self, name, versioning=False, public=False):
        self.buckets[name] = {"objects": {}, "versioning": versioning, "public": public}

    def put(self, bucket, key, data, metadata=None):
        b = self.buckets[bucket]
        etag = hashlib.md5(data).hexdigest()
        versions = b["objects"].setdefault(key, [])
        vid = f"v{len(versions) + 1}" if b["versioning"] else "null"
        obj = {"data": data, "etag": etag, "size": len(data), "meta": metadata or {}, "version": vid}
        if b["versioning"]:
            versions.append(obj)
        else:
            versions[:] = [obj]
        return etag, vid

    def get(self, bucket, key, version=None, user="owner"):
        b = self.buckets[bucket]
        if user != "owner" and not b["public"]:
            raise PermissionError(f"403 AccessDenied: {user} cannot read {bucket}/{key}")
        versions = b["objects"][key]
        obj = versions[-1] if version is None else next(v for v in versions if v["version"] == version)
        return obj["data"]

    def list(self, bucket, prefix="", delimiter=None):
        keys, prefixes = [], set()
        for k in sorted(self.buckets[bucket]["objects"]):
            if not k.startswith(prefix):
                continue
            rest = k[len(prefix):]
            if delimiter and delimiter in rest:
                prefixes.add(prefix + rest.split(delimiter)[0] + delimiter)   # "folder"
            else:
                keys.append(k)
        return keys, sorted(prefixes)

    def multipart(self, bucket, key, parts):
        """S3 multipart ETag: md5 of concatenated binary part md5s + '-' + count."""
        digests = b"".join(hashlib.md5(p).digest() for p in parts)
        etag = hashlib.md5(digests).hexdigest() + f"-{len(parts)}"
        self.put(bucket, key, b"".join(parts))
        self.buckets[bucket]["objects"][key][-1]["etag"] = etag
        return etag


if __name__ == "__main__":
    s3 = ObjectStore()
    s3.create_bucket("course-files", versioning=True)
    s3.create_bucket("public-site", public=True)
    print("put notes:", s3.put("course-files", "csc481/unit1/notes.txt", b"Cloud intro v1",
                              {"content-type": "text/plain"}))
    print("put notes:", s3.put("course-files", "csc481/unit1/notes.txt", b"Cloud intro v2 (fixed)"))
    s3.put("course-files", "csc481/unit2/arch.pdf", b"%PDF-1.4 ...")
    s3.put("course-files", "csc481/readme.md", b"# CSC481")
    s3.put("public-site", "index.html", b"<h1>Hello cloud</h1>")

    print("latest :", s3.get("course-files", "csc481/unit1/notes.txt"))
    print("v1     :", s3.get("course-files", "csc481/unit1/notes.txt", version="v1"))
    keys, folders = s3.list("course-files", prefix="csc481/", delimiter="/")
    print("list csc481/ ->", "keys:", keys, "common prefixes:", folders)
    etag = s3.multipart("course-files", "videos/lecture.mp4", [b"A" * 5000, b"B" * 5000, b"C" * 100])
    print("multipart ETag:", etag)
    print("anonymous read of public-site/index.html:", s3.get("public-site", "index.html", user="anon"))
    try:
        s3.get("course-files", "csc481/readme.md", user="anon")
    except PermissionError as e:
        print(e)
