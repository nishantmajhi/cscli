# Course: CSC481 Introduction to Cloud Computing
# Unit 6: Web services - a RESTful service (SaaS back end)
# A small JSON REST API for a "notes" resource written as a WSGI app
# (wsgiref): GET/POST/PUT/DELETE with proper status codes and an API key
# header. The demo calls the app in-process (no sockets), printing each
# request and response; pass --serve to run it on http://127.0.0.1:8080.
# Run: python3 cloud_rest_web_service.py          (in-process demo)
#      python3 cloud_rest_web_service.py --serve  (then e.g. curl -H "X-API-Key: demo-key" 127.0.0.1:8080/notes)

import io
import json
import sys
from wsgiref.simple_server import make_server
from wsgiref.util import setup_testing_defaults

API_KEY = "demo-key"
NOTES = {1: {"id": 1, "title": "Unit 1", "body": "What is cloud computing?"}}


def app(environ, start_response):
    method, path = environ["REQUEST_METHOD"], environ["PATH_INFO"].rstrip("/")

    def reply(status, obj):
        body = json.dumps(obj).encode()
        start_response(status, [("Content-Type", "application/json"),
                                ("Content-Length", str(len(body)))])
        return [body]

    if environ.get("HTTP_X_API_KEY") != API_KEY:
        return reply("401 Unauthorized", {"error": "missing or bad API key"})
    parts = path.split("/")[1:]
    if not parts or parts[0] != "notes":
        return reply("404 Not Found", {"error": "no such resource"})
    length = int(environ.get("CONTENT_LENGTH") or 0)
    data = json.loads(environ["wsgi.input"].read(length) or b"{}") if length else {}
    if len(parts) == 1:                                   # collection /notes
        if method == "GET":
            return reply("200 OK", list(NOTES.values()))
        if method == "POST":
            if "title" not in data:
                return reply("400 Bad Request", {"error": "title required"})
            nid = max(NOTES, default=0) + 1
            NOTES[nid] = {"id": nid, "title": data["title"], "body": data.get("body", "")}
            return reply("201 Created", NOTES[nid])
        return reply("405 Method Not Allowed", {"error": method})
    nid = int(parts[1]) if parts[1].isdigit() else -1      # item /notes/<id>
    if nid not in NOTES:
        return reply("404 Not Found", {"error": f"note {parts[1]} not found"})
    if method == "GET":
        return reply("200 OK", NOTES[nid])
    if method == "PUT":
        NOTES[nid].update({k: v for k, v in data.items() if k in ("title", "body")})
        return reply("200 OK", NOTES[nid])
    if method == "DELETE":
        del NOTES[nid]
        return reply("204 No Content", {})
    return reply("405 Method Not Allowed", {"error": method})


def call(method, path, body=None, key=API_KEY):
    """Invoke the WSGI app directly, as a test client would."""
    env = {}
    setup_testing_defaults(env)
    raw = json.dumps(body).encode() if body is not None else b""
    env.update(REQUEST_METHOD=method, PATH_INFO=path, CONTENT_LENGTH=str(len(raw)),
               CONTENT_TYPE="application/json")
    env["wsgi.input"] = io.BytesIO(raw)
    if key:
        env["HTTP_X_API_KEY"] = key
    status = []
    out = b"".join(app(env, lambda s, h: status.append(s)))
    print(f"{method:6} {path:10} {json.dumps(body) if body else '':38} -> {status[0]:24} {out.decode()}")


if __name__ == "__main__":
    if "--serve" in sys.argv:
        print("serving on http://127.0.0.1:8080 (Ctrl+C to stop)")
        make_server("127.0.0.1", 8080, app).serve_forever()
    call("GET", "/notes")
    call("POST", "/notes", {"title": "Unit 4", "body": "Map-Reduce"})
    call("POST", "/notes", {"body": "no title"})
    call("GET", "/notes/2")
    call("PUT", "/notes/2", {"body": "Map-Reduce and threads"})
    call("DELETE", "/notes/1")
    call("GET", "/notes/1")
    call("GET", "/notes", key="wrong")
    call("PATCH", "/notes")
    call("GET", "/notes")
