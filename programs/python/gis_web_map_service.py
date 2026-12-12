# Course: CSC482 Geographical Information System
# Unit 6/7: SDI interoperability, client-server architecture, web based GIS
# A miniature OGC-style map server and client in one process: the client
# builds WMS GetCapabilities/GetMap and WFS GetFeature request URLs; the
# server parses the query string, checks parameters, renders the requested
# bounding box of a vector layer into a tiny ASCII "image" or returns
# GeoJSON features - the request/response cycle of web GIS.
# Run: python3 gis_web_map_service.py

import json
from urllib.parse import parse_qs, urlencode, urlparse

LAYERS = {"schools": [("Durbar HS", 85.3157, 27.7041), ("Patan HS", 85.3240, 27.6766),
                      ("Bhaktapur MV", 85.4298, 27.6710), ("Kirtipur SS", 85.2800, 27.6780)],
          "hospitals": [("Bir Hospital", 85.3134, 27.7049), ("Patan Hospital", 85.3189, 27.6683)]}
BASE = "http://localhost/ows"


def client_url(service, request, **params):
    q = {"SERVICE": service, "VERSION": "1.3.0" if service == "WMS" else "2.0.0", "REQUEST": request}
    q.update({k.upper(): v for k, v in params.items()})
    return BASE + "?" + urlencode(q)


def server(url):
    q = {k.upper(): v[0] for k, v in parse_qs(urlparse(url).query).items()}
    req = q.get("REQUEST")
    if req == "GetCapabilities":
        return "200 text/xml", ("<WMS_Capabilities><Layer>" +
                                "".join(f"<Layer><Name>{n}</Name><CRS>EPSG:4326</CRS></Layer>" for n in LAYERS)
                                + "</Layer></WMS_Capabilities>")
    missing = [p for p in (("LAYERS", "BBOX", "WIDTH", "HEIGHT") if req == "GetMap" else ("TYPENAMES",))
               if p not in q]
    if req not in ("GetMap", "GetFeature") or missing:
        return "400 text/xml", f"<ServiceException>missing {missing or 'REQUEST'}</ServiceException>"
    if req == "GetFeature":
        feats = [{"type": "Feature", "properties": {"name": n},
                  "geometry": {"type": "Point", "coordinates": [x, y]}}
                 for n, x, y in LAYERS.get(q["TYPENAMES"], [])]
        return "200 application/geo+json", json.dumps({"type": "FeatureCollection", "features": feats})
    # WMS 1.3.0 with EPSG:4326 uses lat,lon axis order in BBOX
    s, w, n, e = map(float, q["BBOX"].split(","))
    W, H = int(q["WIDTH"]), int(q["HEIGHT"])
    img = [["." for _ in range(W)] for _ in range(H)]
    for li, layer in enumerate(q["LAYERS"].split(",")):
        for name, x, y in LAYERS.get(layer, []):
            if w <= x <= e and s <= y <= n:
                col = min(W - 1, int((x - w) / (e - w) * W))
                row = min(H - 1, int((n - y) / (n - s) * H))
                img[row][col] = "SH"[li % 2]
    return "200 image/x-ascii", "\n".join("".join(r) for r in img)


if __name__ == "__main__":
    for url in (client_url("WMS", "GetCapabilities"),
                client_url("WMS", "GetMap", layers="schools,hospitals", crs="EPSG:4326",
                           bbox="27.66,85.27,27.71,85.44", width=40, height=8, format="image/png"),
                client_url("WFS", "GetFeature", typenames="hospitals", outputformat="application/json"),
                client_url("WMS", "GetMap", layers="schools")):
        status, body = server(url)
        print("GET", url)
        print("->", status)
        print(body if status.endswith("ascii") else body[:300])
        print()
    print("(S = school, H = hospital in the rendered map; north is up)")
