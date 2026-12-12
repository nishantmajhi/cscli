% Course: CSC331 Wireless Networking
% Unit 2.1-2.3: Multipath propagation, LTI channel model and channel correlation
% Tapped-delay-line model h(tau) = sum a_k delta(tau - tau_k): mean excess
% delay, RMS delay spread, coherence bandwidth (~1/(5 sigma_tau)), frequency
% correlation of H(f); Doppler spread and coherence time (~0.423/fD).
% Run: octave --no-gui --quiet wn_multipath_channel.m   (or run in MATLAB)

% Power delay profile (typical urban, delays in microseconds, powers in dB)
tau = [0 0.2 0.5 1.6 2.3 5.0];
PdB = [-3 0 -2 -6 -8 -10];
P = 10.^(PdB / 10);
tm = sum(P .* tau) / sum(P);                      % mean excess delay
t2 = sum(P .* tau.^2) / sum(P);
srms = sqrt(t2 - tm^2);                           % RMS delay spread
fprintf('Mean excess delay %.3f us, RMS delay spread %.3f us\n', tm, srms);
fprintf('Coherence bandwidth: Bc(0.9) ~ 1/(50 sigma) = %.1f kHz, Bc(0.5) ~ 1/(5 sigma) = %.1f kHz\n', ...
        1e3 / (50 * srms), 1e3 / (5 * srms));

% Frequency response H(f) and its correlation versus frequency separation
f = (0:0.005:2) * 1e6;                            % 0..2 MHz
H = zeros(size(f));
for k = 1:numel(tau), H = H + sqrt(P(k)) * exp(-1j * 2 * pi * f * tau(k) * 1e-6); end
fprintf('|H(f)| varies from %.2f to %.2f over 2 MHz (frequency-selective)\n', min(abs(H)), max(abs(H)));
df = [0 10 50 100 200 500] * 1e3;
fprintf('\nFrequency correlation |R(df)| (normalized):\n');
for k = 1:numel(df)
  R = sum(P .* exp(-1j * 2 * pi * df(k) * tau * 1e-6)) / sum(P);
  fprintf('  df = %4.0f kHz: %.3f\n', df(k) / 1e3, abs(R));
end

% LTI channel: y = x * h. Pass a BPSK stream through the sampled channel
% (0.1 us samples) and compare symbol durations with the delay spread
Ts = 0.1; hs = zeros(1, round(max(tau) / Ts) + 1);
for k = 1:numel(tau)
  idx = round(tau(k) / Ts) + 1; hs(idx) = hs(idx) + sqrt(P(k));
end
for Rs = [10e3 1e6]
  Tsym = 1 / Rs * 1e6;                         % microseconds
  sps = round(Tsym / Ts);
  x = kron([1 -1 1 1 -1], ones(1, sps));       % 5 rectangular BPSK symbols
  y = conv(x, hs);
  mid = y(round(sps / 2) + (0:4) * sps);       % sample in the middle of each symbol
  if Tsym > 10 * srms, kind = 'flat'; else, kind = 'frequency-selective (ISI)'; end
  fprintf('\nSymbol rate %g ksym/s: Tsym = %.1f us, Tsym/sigma_tau = %.1f -> %s fading\n', ...
          Rs / 1e3, Tsym, Tsym / srms, kind);
  fprintf('  mid-symbol samples of y = x * h: %s\n', mat2str(round(mid * 100) / 100));
end

% Doppler: v = 60 km/h at 900 MHz
v = 60 / 3.6; fc = 900e6; fD = v * fc / 3e8;
fprintf('\nv = 60 km/h, fc = 900 MHz: fD = %.1f Hz, coherence time Tc = 0.423/fD = %.2f ms\n', ...
        fD, 1e3 * 0.423 / fD);
dt = [0 1 2 5 10] * 1e-3;
fprintf('Time correlation J0(2 pi fD dt): %s at dt = %s ms\n', ...
        mat2str(round(besselj(0, 2 * pi * fD * dt) * 1000) / 1000), mat2str(dt * 1e3));
