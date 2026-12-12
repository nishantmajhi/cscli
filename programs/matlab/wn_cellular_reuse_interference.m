% Course: CSC331 Wireless Networking
% Unit 4.1-4.3: Frequency reuse, cell clusters and co-channel interference
% Valid cluster sizes N = i^2 + ij + j^2, co-channel reuse ratio Q = D/R =
% sqrt(3N), first-tier S/I = (sqrt(3N))^n / i0 with i0 = 6, the exact
% hexagonal-geometry S/I, channels per cell and system capacity.
% Run: octave --no-gui --quiet wn_cellular_reuse_interference.m   (or run in MATLAB)

Ns = [];
for i = 0:4
  for j = i:4
    if i + j > 0, Ns(end+1) = i^2 + i * j + j^2; end %#ok<AGROW>
  end
end
Ns = unique(Ns);
fprintf('Valid cluster sizes N = i^2+ij+j^2: %s\n\n', mat2str(Ns(Ns <= 21)));

n = 4;                                         % path loss exponent
total_ch = 395; cells = 100;                   % e.g. AMPS-like duplex channels, cells in system
fprintf('  N    Q=D/R   S/I(dB) n=4  S/I(dB) n=3  channels/cell  system capacity\n');
for N = [3 4 7 9 12 13 19]
  Q = sqrt(3 * N);
  SI4 = Q^4 / 6; SI3 = Q^3 / 6;
  fprintf('%3d %8.3f %11.2f %12.2f %12d %14d\n', N, Q, 10 * log10(SI4), 10 * log10(SI3), ...
          floor(total_ch / N), floor(total_ch / N) * cells);
end

% Required N for S/I >= 18 dB (AMPS) with n = 4
for N = Ns
  if 10 * log10(sqrt(3 * N)^n / 6) >= 18, break; end
end
fprintf('\nSmallest N with S/I >= 18 dB for n = 4: N = %d\n', N);

% Worst case: mobile at the cell edge, exact distances to the 6 first-tier
% interferers for N = 7 (D-R, D-R, D, D, D+R, D+R approximation)
R = 1; D = sqrt(21) * R;
SI = R^-n / (2 * (D - R)^-n + 2 * D^-n + 2 * (D + R)^-n);
fprintf('N = 7 worst-case (cell edge) S/I = %.2f dB vs %.2f dB from the simple formula\n', ...
        10 * log10(SI), 10 * log10(sqrt(21)^4 / 6));
% Sectoring: 120-degree sectors leave only 2 first-tier interferers
SI120 = R^-n / ((D + 0.7 * R)^-n + D^-n);
fprintf('With 120-degree sectoring the worst-case S/I rises to %.2f dB\n', 10 * log10(SI120));

% Adjacent channel interference: near-far ratio
d1 = 0.1; d2 = 2;                              % km, desired far, interferer near
fprintf('Near-far: interferer at %.1f km vs desired at %.1f km is %.1f dB stronger (n = 4)\n', ...
        d1, d2, 10 * n * log10(d2 / d1));
