% Course: CSC331 Wireless Networking
% Unit 3.2.3: Diversity - selection combining (SC), equal gain combining (EGC)
% and maximal ratio combining (MRC) of L independent Rayleigh branches for
% BPSK. MRC weights each branch by conj(h); theory for MRC uses the
% closed-form Pb = p^L sum_k C(L-1+k, k) (1-p)^k, p = (1 - mu)/2.
% Run: octave --no-gui --quiet wn_diversity_combining.m   (or run in MATLAB)

rand('seed', 9); randn('seed', 9);
N = 100000;
b = rand(1, N) > 0.5; s = 2 * b - 1;
EbN0dB = 10; g = 10^(EbN0dB / 10); N0 = 1 / g;
fprintf('Average Eb/N0 per branch = %d dB\n\n', EbN0dB);
fprintf(' L   SC(sim)    EGC(sim)   MRC(sim)   MRC(theory)\n');
for L = [1 2 3 4]
  h = (randn(L, N) + 1j * randn(L, N)) / sqrt(2);
  y = h .* repmat(s, L, 1) + sqrt(N0 / 2) * (randn(L, N) + 1j * randn(L, N));
  % Selection: use the branch with the largest |h|
  [~, best] = max(abs(h), [], 1);
  idx = sub2ind([L N], best, 1:N);
  sc = real(conj(h(idx)) .* y(idx)) > 0;
  % Equal gain: co-phase and add with unit weights
  egc = real(sum(exp(-1j * angle(h)) .* y, 1)) > 0;
  % Maximal ratio: weight by conj(h)
  mrc = real(sum(conj(h) .* y, 1)) > 0;
  mu = sqrt(g / (1 + g)); p = (1 - mu) / 2;
  k = 0:L-1;
  th = p^L * sum(arrayfun(@(kk) nchoosek(L - 1 + kk, kk), k) .* (1 - p).^k);
  fprintf('%2d %10.5f %10.5f %10.5f %11.5f\n', L, mean(sc ~= b), mean(egc ~= b), mean(mrc ~= b), th);
end

% Output SNR of MRC is the sum of the branch SNRs
L = 4; h = (randn(L, N) + 1j * randn(L, N)) / sqrt(2);
gsum = sum(abs(h).^2, 1) * g; gsel = max(abs(h).^2, [], 1) * g;
fprintf('\nL = 4: mean output SNR, MRC %.2f dB (theory %.2f), SC %.2f dB (theory %.2f)\n', ...
        10 * log10(mean(gsum)), 10 * log10(L * g), 10 * log10(mean(gsel)), 10 * log10(g * sum(1 ./ (1:L))));
fprintf('P(output SNR < 0 dB): single branch %.4f, SC %.5f, MRC %.5f\n', ...
        mean(abs(h(1, :)).^2 * g < 1), mean(gsel < 1), mean(gsum < 1));
