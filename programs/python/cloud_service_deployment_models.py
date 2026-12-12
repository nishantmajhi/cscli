# Course: CSC481 Introduction to Cloud Computing
# Unit 1/2: Types of cloud and cloud services - IaaS, PaaS, SaaS; public,
# private, community and hybrid clouds
# Prints the shared-responsibility matrix (who manages each layer in
# on-premises, IaaS, PaaS and SaaS) and scores the four deployment models
# against an organization's weighted requirements to recommend one.
# Run: python3 cloud_service_deployment_models.py

LAYERS = ["applications", "data", "runtime", "middleware", "operating system",
          "virtualization", "servers", "storage", "networking"]
CUSTOMER_MANAGES = {"on-premises": 9, "IaaS": 5, "PaaS": 2, "SaaS": 0}   # top-N layers

# 1 (poor) .. 5 (excellent) for each deployment model
MODELS = {
    "public":    {"cost": 5, "scalability": 5, "control": 2, "security/compliance": 3, "setup speed": 5},
    "private":   {"cost": 2, "scalability": 2, "control": 5, "security/compliance": 5, "setup speed": 2},
    "community": {"cost": 4, "scalability": 3, "control": 3, "security/compliance": 5, "setup speed": 3},
    "hybrid":    {"cost": 3, "scalability": 4, "control": 4, "security/compliance": 4, "setup speed": 3},
}
ORGS = {
    "startup (web app)": {"cost": 5, "scalability": 4, "control": 1, "security/compliance": 2, "setup speed": 5},
    "bank (customer data)": {"cost": 2, "scalability": 2, "control": 5, "security/compliance": 5, "setup speed": 1},
    "group of hospitals": {"cost": 3, "scalability": 1, "control": 3, "security/compliance": 5, "setup speed": 1},
    "retailer (seasonal peaks)": {"cost": 3, "scalability": 5, "control": 5, "security/compliance": 4, "setup speed": 1},
}


if __name__ == "__main__":
    models = list(CUSTOMER_MANAGES)
    print("Who manages each layer (C = customer, P = provider):")
    print(f"  {'layer':17}" + "".join(f"{m:>13}" for m in models))
    for i, layer in enumerate(LAYERS):
        print(f"  {layer:17}" + "".join(f"{'C' if i < CUSTOMER_MANAGES[m] else 'P':>13}"
                                        for m in models))
    print("  examples: IaaS = EC2/Azure VMs, PaaS = App Engine/Azure App Service, SaaS = Gmail/Office 365")

    print("\nDeployment model recommendation (weighted score = sum weight x rating):")
    for org, weights in ORGS.items():
        scores = {m: sum(weights[k] * r[k] for k in weights) for m, r in MODELS.items()}
        best = max(scores, key=scores.get)
        print(f"  {org:26} " + "  ".join(f"{m} {s:3d}" for m, s in scores.items()) + f"  -> {best}")
