# Course: CSC481 Introduction to Cloud Computing
# Unit 2/6: Cloud design using SOA; web services (SOAP)
# Service-oriented architecture in miniature: services publish a
# description to a registry (UDDI-like), a client discovers a service by
# capability, builds a SOAP 1.1 envelope with xml.etree, the service parses
# it, executes the operation and returns a SOAP response or a SOAP Fault.
# Run: python3 cloud_soap_soa_registry.py

import xml.etree.ElementTree as ET

SOAP = "http://schemas.xmlsoap.org/soap/envelope/"
NS = "urn:example:services"
ET.register_namespace("soap", SOAP)
ET.register_namespace("svc", NS)


class Registry:
    def __init__(self):
        self.entries = []

    def publish(self, name, capability, endpoint, operations):
        self.entries.append(dict(name=name, capability=capability, endpoint=endpoint,
                                 operations=operations))

    def find(self, capability):
        return [e for e in self.entries if e["capability"] == capability]


def envelope(op, params):
    env = ET.Element(f"{{{SOAP}}}Envelope")
    body = ET.SubElement(env, f"{{{SOAP}}}Body")
    call = ET.SubElement(body, f"{{{NS}}}{op}")
    for k, v in params.items():
        ET.SubElement(call, f"{{{NS}}}{k}").text = str(v)
    return ET.tostring(env, encoding="unicode")


class CurrencyService:
    RATES = {("USD", "NPR"): 133.5, ("INR", "NPR"): 1.6, ("EUR", "NPR"): 145.0}

    def handle(self, xml_text):
        body = ET.fromstring(xml_text).find(f"{{{SOAP}}}Body")
        call = body[0]
        op = call.tag.split("}")[1]
        args = {c.tag.split("}")[1]: c.text for c in call}
        try:
            if op != "Convert":
                raise ValueError(f"unknown operation {op}")
            rate = self.RATES[(args["from"], args["to"])]
            result = float(args["amount"]) * rate
            return envelope("ConvertResponse", {"result": f"{result:.2f}", "rate": rate})
        except (KeyError, ValueError) as e:
            env = ET.Element(f"{{{SOAP}}}Envelope")
            fault = ET.SubElement(ET.SubElement(env, f"{{{SOAP}}}Body"), f"{{{SOAP}}}Fault")
            ET.SubElement(fault, "faultcode").text = "soap:Client"
            ET.SubElement(fault, "faultstring").text = f"cannot convert: {e}"
            return ET.tostring(env, encoding="unicode")


if __name__ == "__main__":
    registry = Registry()
    services = {"http://fx.example/soap": CurrencyService()}
    registry.publish("FXConverter", "currency-conversion", "http://fx.example/soap", ["Convert"])
    registry.publish("WeatherNow", "weather", "http://wx.example/soap", ["Forecast"])

    found = registry.find("currency-conversion")[0]
    print("discovered:", found)
    for params in ({"amount": 100, "from": "USD", "to": "NPR"},
                   {"amount": 5000, "from": "INR", "to": "NPR"},
                   {"amount": 10, "from": "JPY", "to": "NPR"}):
        req = envelope("Convert", params)
        print("\nrequest :", req)
        resp = services[found["endpoint"]].handle(req)     # transport (HTTP POST) omitted
        print("response:", resp)
        root = ET.fromstring(resp)
        fault = root.find(f".//{{{SOAP}}}Fault")
        if fault is not None:
            print("client sees fault:", fault.find("faultstring").text)
        else:
            print("client sees result:", root.find(f".//{{{NS}}}result").text, "NPR")
