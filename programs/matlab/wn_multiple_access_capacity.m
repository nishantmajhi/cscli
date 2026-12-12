% Course: CSC331 Wireless Networking
% Unit 3.3: Conflict-free multiple access technologies and spectral efficiency
% Number of channels and spectral efficiency of FDMA, TDMA and CDMA systems
% for a given spectrum, and the CDMA capacity estimate
% N = 1 + (W/R)/(Eb/I0) * 1/(1+f) * Gv * Gs (interference limited).
% Run: octave --no-gui --quiet wn_multiple_access_capacity.m   (or run in MATLAB)

Bt = 12.5e6;                                 % one-way spectrum (Hz)
Bguard = 10e3;                               % guard band at each edge
% FDMA (AMPS-like): 30 kHz channels
Bc = 30e3;
Nf = floor((Bt - 2 * Bguard) / Bc);
fprintf('FDMA: (%.2f MHz - 2 x %d kHz guard) / %d kHz = %d channels\n', Bt / 1e6, Bguard / 1e3, Bc / 1e3, Nf);
% TDMA (GSM-like): 200 kHz carriers with 8 time slots each
Bc = 200e3; slots = 8;
Nt = floor((Bt - 2 * Bguard) / Bc) * slots;
fprintf('TDMA: %d carriers x %d slots = %d channels\n', floor((Bt - 2 * Bguard) / Bc), slots, Nt);
% TDMA frame efficiency
bits_frame = 1250; overhead = 156.25 + 8 * 42.25;       % guard + training etc.
fprintf('TDMA frame efficiency = 1 - overhead/frame = %.1f%%\n', 100 * (1 - overhead / bits_frame));

% Spectral efficiency (Erlang/MHz/km^2) for a cellular layout
N = 7; Acell = 8;                            % cluster size, cell area km^2
for name = {'FDMA', 'TDMA'}
  if strcmp(name{1}, 'FDMA'), ch = Nf; else, ch = Nt; end
  per_cell = floor(ch / N);
  A = per_cell * 0.9;                        % roughly 90% channel occupancy
  fprintf('%s: %d channels/cell, spectral efficiency %.3f Erlang/MHz/km^2\n', ...
          name{1}, per_cell, A / (Bt / 1e6) / Acell);
end

% CDMA capacity (IS-95-like)
W = 1.25e6; R = 9600;
fprintf('\nCDMA: W/R = %.1f (processing gain %.1f dB)\n', W / R, 10 * log10(W / R));
fprintf('  Eb/I0(dB)  users (single cell)  users (f=0.55, Gv=2.5, Gs=2.55)\n');
for EbI0dB = [5 6 7 8]
  e = 10^(EbI0dB / 10);
  n1 = 1 + (W / R) / e;
  n2 = 1 + (W / R) / e / (1 + 0.55) * 2.5 * 2.55;
  fprintf('  %6d %16.1f %25.1f\n', EbI0dB, n1, n2);
end
carriers = floor(Bt / W);
fprintf('CDMA in %.2f MHz: %d carriers of %.2f MHz, frequency reuse N = 1\n', Bt / 1e6, carriers, W / 1e6);
