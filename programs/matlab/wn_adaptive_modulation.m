% Course: CSC331 Wireless Networking
% Unit 7.2.3: Adaptive modulation - choosing BPSK / QPSK / 16-QAM / 64-QAM
% from the instantaneous SNR so the BER stays below a target. Uses the
% M-QAM symbol error approximation and simulated 16-QAM to check it, then
% runs the scheme over a Rayleigh-fading channel and reports throughput.
% Run: octave --no-gui --quiet wn_adaptive_modulation.m   (or run in MATLAB)

Q = @(x) 0.5 * erfc(x / sqrt(2));
% Approximate BER of square M-QAM (Gray), gamma = Es/N0
berM = @(M, g) (M == 2) .* Q(sqrt(2 * g)) + (M > 2) .* ...
       (4 / log2(M)) * (1 - 1 / sqrt(M)) .* Q(sqrt(3 * g / (M - 1)));
Ms = [2 4 16 64]; names = {'BPSK', 'QPSK', '16-QAM', '64-QAM'};
target = 1e-3;
% SNR thresholds where each scheme reaches the target BER
g = 10.^((0:0.01:30) / 10);
thr = zeros(1, 4);
for k = 1:4
  thr(k) = 10 * log10(g(find(berM(Ms(k), g) <= target, 1)));
  fprintf('%-7s %d bits/symbol needs SNR >= %5.2f dB for BER <= %g\n', names{k}, log2(Ms(k)), thr(k), target);
end

% Check 16-QAM by simulation at 16 dB
rand('seed', 14); randn('seed', 14);
N = 50000; lev = [-3 -1 3 1];                  % Gray order for 2 bits per axis
b = rand(N, 4) > 0.5;
I = lev(b(:, 1) * 2 + b(:, 2) + 1); Qd = lev(b(:, 3) * 2 + b(:, 4) + 1);
s = (I + 1j * Qd).' / sqrt(10);                % Es = 1
gdb = 16; r = s + sqrt(10^(-gdb / 10) / 2) * (randn(N, 1) + 1j * randn(N, 1));
pts = [-3 -1 1 3];
[~, iI] = min(abs(repmat(real(r) * sqrt(10), 1, 4) - repmat(pts, N, 1)), [], 2);
[~, iQ] = min(abs(repmat(imag(r) * sqrt(10), 1, 4) - repmat(pts, N, 1)), [], 2);
lvlbits = [0 0; 0 1; 1 1; 1 0];                  % level index -> bits (-3,-1,1,3)
bh = [lvlbits(iI, :) lvlbits(iQ, :)];
fprintf('\n16-QAM at %d dB: simulated BER %.5f, approximation %.5f\n', gdb, mean(bh(:) ~= b(:)), berM(16, 10^(gdb / 10)));

% Adaptive scheme over Rayleigh fading (mean SNR 20 dB)
h2 = (randn(1, 100000).^2 + randn(1, 100000).^2) / 2;
snr = 10 * log10(100 * h2);                    % instantaneous SNR in dB (mean 20 dB)
choice = zeros(size(snr));
for k = 1:4, choice(snr >= thr(k)) = k; end
fprintf('\nMean SNR 20 dB over Rayleigh fading:\n');
fprintf('  outage (no scheme meets target): %.2f%%\n', 100 * mean(choice == 0));
for k = 1:4, fprintf('  %-7s used %.1f%% of the time\n', names{k}, 100 * mean(choice == k)); end
bps = [0 log2(Ms)];
fprintf('Average throughput %.2f bits/symbol (fixed QPSK would give 2 with %.1f%% outage)\n', ...
        mean(bps(choice + 1)), 100 * mean(snr < thr(2)));
