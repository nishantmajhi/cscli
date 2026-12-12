# Course: CSC383 Neural Networks
# Unit 8: Real-Time Recurrent Learning (RTRL, Williams and Zipser)
# A fully recurrent net of N tanh units; unit 0 is the output. Instead of
# unfolding in time (BPTT), RTRL carries the sensitivities
# p[k][i][j] = d y_k / d w_ij forward and updates the weights at every
# time step - truly on-line. Task: output the input of the previous step.
# Run: python3 nn_real_time_recurrent_learning.py

import random
from math import tanh

N = 4                       # recurrent units (unit 0 is the output)
M = 2                       # external inputs: x(t) and a bias of 1


def main():
    rng = random.Random(2)
    # w[i][j]: weight into unit i from z_j, z = [y_0..y_{N-1}, x, 1]
    w = [[rng.uniform(-0.3, 0.3) for _ in range(N + M)] for _ in range(N)]
    y = [0.0] * N
    p = [[[0.0] * (N + M) for _ in range(N)] for _ in range(N)]   # p[k][i][j]
    eta = 0.05
    x_prev, err_sum = 0.0, 0.0
    print(f"RTRL with {N} fully recurrent tanh units; target d(t) = x(t-1)")
    for t in range(1, 6001):
        x = rng.uniform(-1, 1)
        z = y + [x, 1.0]
        net = [sum(w[i][j] * z[j] for j in range(N + M)) for i in range(N)]
        y_new = [tanh(v) for v in net]
        # sensitivity recursion: p_k,ij(t+1) = f'(net_k) [sum_l w_kl p_l,ij(t) + delta_ki z_j]
        p_new = [[[(1 - y_new[k] ** 2) *
                   (sum(w[k][l] * p[l][i][j] for l in range(N)) + (z[j] if k == i else 0.0))
                   for j in range(N + M)] for i in range(N)] for k in range(N)]
        y, p = y_new, p_new
        e = x_prev - y[0]                       # only unit 0 has a target
        err_sum += e * e
        for i in range(N):                      # on-line weight change
            for j in range(N + M):
                w[i][j] += eta * e * p[0][i][j]
        x_prev = x
        if t % 1000 == 0:
            print(f"   step {t:5}: mean squared error over last 1000 steps {err_sum / 1000:.4f}")
            err_sum = 0.0

    print("\n   x(t)    target x(t-1)   output y0(t)")
    for _ in range(6):
        x = rng.uniform(-1, 1)
        z = y + [x, 1.0]
        y = [tanh(sum(w[i][j] * z[j] for j in range(N + M))) for i in range(N)]
        print(f"   {x:+.3f}    {x_prev:+.3f}          {y[0]:+.3f}")
        x_prev = x
    print("\nRTRL costs O(N^4) per step (here tiny), but needs no stored history,")
    print("unlike BPTT, which must keep the whole unfolded sequence.")


if __name__ == "__main__":
    main()
