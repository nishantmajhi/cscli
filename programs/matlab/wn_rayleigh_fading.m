% Course: CSC331 Wireless Networking
% Unit 2.5: Small-scale multipath fading - Rayleigh fading simulation
% Clarke's model by sum of sinusoids: many scattered paths with random angles
% and phases give a complex Gaussian channel h(t) whose envelope is Rayleigh.
% Checks the envelope distribution, level crossing rate, average fade
% duration, and BPSK BER in Rayleigh fading vs AWGN.
% Run: octave --no-gui --quiet wn_rayleigh_fading.m   (or run in MATLAB)

rand('seed', 8); randn('seed', 8);
fD = 50; fs = 5000; T = 20;                    % max Doppler (Hz), sample rate, seconds
t = (0:1/fs:T - 1/fs);
M = 64;                                        % number of scattered paths
alpha = 2 * pi * rand(1, M); phi = 2 * pi * rand(1, M);
h = zeros(size(t));
for m = 1:M
  h = h + exp(1j * (2 * pi * fD * cos(alpha(m)) * t + phi(m)));
end
h = h / sqrt(M);                               % E|h|^2 = 1
r = abs(h);
fprintf('Mean power E|h|^2 = %.3f (1), mean envelope %.3f (theory sqrt(pi)/2 = %.3f)\n', ...
        mean(r.^2), mean(r), sqrt(pi) / 2);

% Envelope histogram vs Rayleigh pdf p(r) = 2r exp(-r^2) for E[r^2] = 1
edges = 0:0.25:2.5;
cnt = histc(r, edges); cnt = cnt(1:end-1) / numel(r) / 0.25;
fprintf('\n  r      histogram  Rayleigh pdf\n');
for k = 1:numel(edges) - 1
  rc = edges(k) + 0.125;
  fprintf('%5.3f %10.3f %12.3f\n', rc, cnt(k), 2 * rc * exp(-rc^2));
end

% Level crossing rate and average fade duration at rho = R / Rrms
fprintf('\n  rho(dB)   LCR sim   LCR theory   AFD sim(ms)  AFD theory(ms)\n');
for rho_dB = [-20 -10 -3 0]
  rho = 10^(rho_dB / 20);
  down = nnz(r(1:end-1) >= rho & r(2:end) < rho) / T;            % downward crossings/s
  Nr = sqrt(2 * pi) * fD * rho * exp(-rho^2);
  afd = mean(r < rho) / max(down, eps);
  afd_th = (exp(rho^2) - 1) / (rho * fD * sqrt(2 * pi));
  fprintf('%7d %10.1f %11.1f %12.2f %14.2f\n', rho_dB, down, Nr, 1e3 * afd, 1e3 * afd_th);
end

% BPSK in flat Rayleigh fading with perfect channel knowledge
Q = @(x) 0.5 * erfc(x / sqrt(2));
N = 200000; b = rand(1, N) > 0.5; s = 2 * b - 1;
hh = (randn(1, N) + 1j * randn(1, N)) / sqrt(2);                % independent fades
fprintf('\nEb/N0(dB)  Rayleigh sim  Rayleigh theory  AWGN theory\n');
for g = [0 10 20 30]
  N0 = 10^(-g / 10);
  y = hh .* s + sqrt(N0 / 2) * (randn(1, N) + 1j * randn(1, N));
  dec = real(conj(hh) .* y) > 0;                                % coherent detection
  gb = 10^(g / 10);
  fprintf('%6d %13.5f %15.5f %13.2e\n', g, mean(dec ~= b), 0.5 * (1 - sqrt(gb / (1 + gb))), Q(sqrt(2 * gb)));
end
disp('Fading makes BER fall only as 1/(4 Eb/N0): diversity is needed.');
