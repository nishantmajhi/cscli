% Course: CSC331 Wireless Networking
% Unit 2.4: Large-scale path loss models
% Free space (Friis) PL = 20log10(4 pi d / lambda); two-ray ground reflection
% PL = 40log10(d) - 20log10(ht hr) beyond the crossover distance; log-distance
% with log-normal shadowing; Okumura-Hata for urban/suburban/open areas.
% Run: octave --no-gui --quiet wn_path_loss_models.m   (or run in MATLAB)

c = 3e8; f = 900e6; lambda = c / f;
ht = 30; hr = 1.5;                             % antenna heights (m)
Pt_dBm = 43; Gt = 0; Gr = 0;                   % 20 W transmitter, isotropic antennas
d = [0.1 0.5 1 2 5 10 20] * 1e3;              % distances (m)

fs = 20 * log10(4 * pi * d / lambda);
dc = 4 * pi * ht * hr / lambda;                % two-ray crossover distance
tr = 40 * log10(d) - 20 * log10(ht * hr);
tr(d < dc) = fs(d < dc);                       % before crossover use free space
n = 3.5; d0 = 100;                             % log-distance model, PL(d0) from free space
ld = 20 * log10(4 * pi * d0 / lambda) + 10 * n * log10(d / d0);

% Okumura-Hata (150-1500 MHz, d in km, heights in m)
fM = f / 1e6; dk = d / 1e3;
a_hr = (1.1 * log10(fM) - 0.7) * hr - (1.56 * log10(fM) - 0.8);     % small/medium city
urban = 69.55 + 26.16 * log10(fM) - 13.82 * log10(ht) - a_hr + (44.9 - 6.55 * log10(ht)) * log10(dk);
suburban = urban - 2 * (log10(fM / 28))^2 - 5.4;
open_ = urban - 4.78 * (log10(fM))^2 + 18.33 * log10(fM) - 40.94;

fprintf('f = %d MHz, lambda = %.3f m, ht = %d m, hr = %.1f m, crossover dc = %.0f m\n\n', ...
        fM, lambda, ht, hr, dc);
fprintf('  d(km)  FreeSpace  TwoRay  LogDist(n=%.1f)  Hata-urban  suburban   open\n', n);
for k = 1:numel(d)
  fprintf('%7.1f %9.1f %8.1f %12.1f %12.1f %9.1f %7.1f\n', dk(k), fs(k), tr(k), ld(k), urban(k), suburban(k), open_(k));
end
fprintf('\nReceived power at 5 km (Pt = %d dBm): free space %.1f dBm, Hata urban %.1f dBm\n', ...
        Pt_dBm, Pt_dBm + Gt + Gr - fs(5), Pt_dBm + Gt + Gr - urban(5));
fprintf('Free space loses 20 dB/decade, two-ray 40 dB/decade, Hata urban %.1f dB/decade\n', ...
        44.9 - 6.55 * log10(ht));

% Log-normal shadowing: fraction of locations at 2 km with Pr above sensitivity
randn('seed', 7);
sigma = 8; Pr_mean = Pt_dBm - ld(4); sens = -95;
Pr = Pr_mean + sigma * randn(1, 100000);
Q = @(x) 0.5 * erfc(x / sqrt(2));
fprintf('\nShadowing sigma = %d dB at 2 km: mean Pr %.1f dBm; P(Pr > %d dBm) sim %.3f, theory %.3f\n', ...
        sigma, Pr_mean, sens, mean(Pr > sens), Q((sens - Pr_mean) / sigma));
