# Course: CSC385 Cognitive Science
# Unit 6/8: Structure and function in the brain - a neurally inspired model
# Simulates a leaky integrate-and-fire neuron, tau dV/dt = -(V - V_rest) + R I,
# with Euler steps: prints the membrane trace for one input, the firing-rate
# (f-I) curve with its threshold current, and compares the simulated rate
# with the analytic formula 1 / (t_ref + tau ln(RI / (RI - theta))).
# Run: python3 cog_integrate_and_fire_neuron.py

import math

TAU, R = 0.020, 10e6                      # 20 ms membrane time constant, 10 MOhm
V_REST, V_TH, V_RESET = -0.070, -0.054, -0.070
T_REF, DT = 0.002, 0.0001                 # 2 ms refractory period, 0.1 ms step


def simulate(i_amp, t_end=1.0, record=False):
    v, t, spikes, refr, trace = V_REST, 0.0, [], 0.0, []
    while t < t_end:
        if refr > 0:
            refr -= DT
        else:
            v += DT / TAU * (-(v - V_REST) + R * i_amp)
            if v >= V_TH:                  # threshold crossed: spike and reset
                spikes.append(t)
                v, refr = V_RESET, T_REF
        if record:
            trace.append((t, v))
        t += DT
    return spikes, trace


def analytic_rate(i_amp):
    ri, theta = R * i_amp, V_TH - V_REST
    if ri <= theta:
        return 0.0
    return 1 / (T_REF + TAU * math.log(ri / (ri - theta)))


if __name__ == "__main__":
    spikes, trace = simulate(2.0e-9, t_end=0.1, record=True)
    print("I = 2.0 nA for 100 ms: membrane potential (every 2 ms)")
    for t, v in trace[::20]:
        bar = int((v - V_REST) / (V_TH - V_REST) * 40)
        mark = " SPIKE" if any(abs(t - s) < 0.001 for s in spikes) else ""
        print(f"  {t * 1000:5.1f} ms {v * 1000:7.2f} mV |{'#' * max(bar, 0)}{mark}")
    print(f"spike times (ms): {[round(s * 1000, 1) for s in spikes]}")

    print(f"\nthreshold (rheobase) current = (V_th - V_rest)/R = {(V_TH - V_REST) / R * 1e9:.2f} nA")
    print(f"{'I (nA)':>7} {'simulated Hz':>13} {'analytic Hz':>12}")
    for i_na in (1.0, 1.5, 1.7, 2.0, 3.0, 5.0, 10.0):
        rate = len(simulate(i_na * 1e-9)[0])
        print(f"{i_na:7.1f} {rate:13d} {analytic_rate(i_na * 1e-9):12.1f}")
    print("Below threshold the neuron is silent; above it the rate rises and saturates")
    print(f"at 1/t_ref = {1 / T_REF:.0f} Hz - rate coding of stimulus intensity.")
