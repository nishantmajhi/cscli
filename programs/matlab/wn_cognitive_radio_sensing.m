% Course: CSC331 Wireless Networking
% Unit 7.2.4: Cognitive radio - spectrum sensing by energy detection
% The secondary user sums |y|^2 over N samples and declares the channel busy
% if the energy exceeds a threshold set for a target false-alarm probability.
% Shows Pd vs SNR, the ROC, and a simple dynamic spectrum access run.
% Run: octave --no-gui --quiet wn_cognitive_radio_sensing.m   (or run in MATLAB)

Q = @(x) 0.5 * erfc(x / sqrt(2));
Qinv = @(p) sqrt(2) * erfcinv(2 * p);
randn('seed', 15); rand('seed', 15);
N = 200; trials = 5000; Pfa = 0.05; s2n = 1;    % noise variance 1 (complex)
% Threshold from the Gaussian approximation of the noise-only energy
lam = s2n * (N + Qinv(Pfa) * sqrt(N));
noise = @(m) sqrt(s2n / 2) * (randn(N, m) + 1j * randn(N, m));
E0 = sum(abs(noise(trials)).^2, 1);
fprintf('N = %d samples, target Pfa = %.2f, threshold %.1f -> simulated Pfa %.3f\n', ...
        N, Pfa, lam, mean(E0 > lam));

fprintf('\n SNR(dB)   Pd(sim)   Pd(theory)\n');
for snr_db = [-20 -15 -12 -10 -8 -5]
  ps = 10^(snr_db / 10);
  x = sqrt(ps / 2) * (randn(N, trials) + 1j * randn(N, trials));   % primary signal
  E1 = sum(abs(x + noise(trials)).^2, 1);
  pd_th = Q((lam - N * (1 + ps)) / (sqrt(N) * (1 + ps)));
  fprintf('%7d %10.3f %11.3f\n', snr_db, mean(E1 > lam), pd_th);
end

% ROC at -10 dB: Pd for several Pfa
ps = 10^(-1);
fprintf('\nROC at SNR = -10 dB:\n');
for pf = [0.01 0.05 0.1 0.2]
  fprintf('  Pfa = %.2f -> Pd = %.3f\n', pf, Q((s2n * (N + Qinv(pf) * sqrt(N)) - N * (1 + ps)) / (sqrt(N) * (1 + ps))));
end

% Dynamic spectrum access: 5 channels, primary users busy 60% of the time
ch = 5; slots = 2000; busy = rand(ch, slots) < 0.6;
ps = 10^(-0.8);                                 % primary SNR at the SU = -8 dB
used = 0; coll = 0;
for t = 1:slots
  for c = 1:ch
    y = sqrt(ps / 2) * busy(c, t) * (randn(N, 1) + 1j * randn(N, 1)) + noise(1);
    if sum(abs(y).^2) < lam                     % sensed idle -> transmit here
      used = used + 1; coll = coll + busy(c, t);
      break;
    end
  end
end
fprintf('\nDSA: SU transmitted in %.1f%% of slots (an idle channel existed in %.1f%%),\n', ...
        100 * used / slots, 100 * mean(any(~busy, 1)));
fprintf('     collisions with primary users in %.2f%% of its transmissions\n', 100 * coll / max(used, 1));
disp('Collisions come from missed detections (1 - Pd at -8 dB): more samples N reduce them.');
