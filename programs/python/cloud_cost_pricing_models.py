# Course: CSC481 Introduction to Cloud Computing
# Unit 1: Benefits and challenges of cloud computing; cloud adoption
# Compares the cost of running a workload on-premises (capital expense
# amortized) with cloud on-demand, reserved (1-year commitment) and spot
# pricing (with interruptions), for steady and bursty usage; prints the
# break-even utilization and a 3-year total cost of ownership (TCO).
# Run: python3 cloud_cost_pricing_models.py

HOURS_YEAR = 8760
ON_DEMAND = 0.20            # USD per instance-hour (illustrative prices)
RESERVED_UPFRONT, RESERVED_HOURLY = 700.0, 0.06
SPOT, SPOT_INTERRUPT = 0.07, 0.10          # 10% of work redone after interruptions
SERVER_CAPEX, SERVER_LIFE, OPEX_YEAR = 3000.0, 3, 400.0   # power, cooling, admin per server


def yearly_cost(hours_used):
    return {
        "on-demand": ON_DEMAND * hours_used,
        "reserved (1 yr)": RESERVED_UPFRONT + RESERVED_HOURLY * hours_used,
        "spot": SPOT * hours_used * (1 + SPOT_INTERRUPT),
        "on-premises": SERVER_CAPEX / SERVER_LIFE + OPEX_YEAR,
    }


if __name__ == "__main__":
    print("Cost of ONE server-equivalent for a year at different utilizations (USD):")
    print(f"{'utilization':>11} " + " ".join(f"{k:>16}" for k in yearly_cost(1)))
    for u in (0.1, 0.25, 0.5, 0.75, 1.0):
        c = yearly_cost(u * HOURS_YEAR)
        print(f"{u:10.0%} " + " ".join(f"{v:16.0f}" for v in c.values()))

    be = (RESERVED_UPFRONT) / (ON_DEMAND - RESERVED_HOURLY)
    print(f"\nreserved beats on-demand above {be:.0f} h/year ({be / HOURS_YEAR:.0%} utilization)")
    onprem = SERVER_CAPEX / SERVER_LIFE + OPEX_YEAR
    print(f"on-premises beats on-demand above {onprem / ON_DEMAND:.0f} h/year "
          f"({onprem / ON_DEMAND / HOURS_YEAR:.0%} utilization)")

    print("\nBursty workload over 3 years: 4 servers baseline, 20 servers for 2 months a year")
    base_h = 4 * HOURS_YEAR
    burst_h = 16 * 24 * 61
    onprem_3y = 20 * (SERVER_CAPEX + 3 * OPEX_YEAR)               # must buy for the peak
    cloud_3y = 3 * (4 * (RESERVED_UPFRONT + RESERVED_HOURLY * HOURS_YEAR) + ON_DEMAND * burst_h)
    ondemand_3y = 3 * ON_DEMAND * (base_h + burst_h)
    print(f"  on-premises sized for peak (20 servers): {onprem_3y:10.0f} USD")
    print(f"  cloud all on-demand                    : {ondemand_3y:10.0f} USD")
    print(f"  cloud reserved baseline + on-demand burst: {cloud_3y:8.0f} USD")
    print("Pay-per-use wins for variable load; owning or reserving wins for steady high use.")
