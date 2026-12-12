% Course: CSC331 Wireless Networking
% Lab 4: Pulse shaping filters - rectangular, sinc, raised cosine (RC) and
% root raised cosine (RRC). Computes the impulse responses for roll-off
% alpha, checks the Nyquist zero-ISI property, bandwidth (1+alpha)/(2T),
% shows that RRC (tx) * RRC (rx) = RC, and measures ISI after filtering.
% Run: octave --no-gui --quiet wn_pulse_shaping.m   (or run in MATLAB)

T = 1; sps = 8; span = 6;                     % symbol period, samples per symbol, +/- symbols
t = (-span * sps:span * sps) / sps;           % time in symbols
% Raised cosine h(t) = sinc(t/T) cos(pi a t/T) / (1 - (2 a t/T)^2); at the
% points |t| = T/(2a) the limit is (pi/4) sinc(1/(2a)).
sincf = @(x) sin(pi * x + (x == 0)) ./ (pi * x + (x == 0)) .* (x ~= 0) + (x == 0);
RC = zeros(4, numel(t)); alphas = [0 0.25 0.5 1];
for i = 1:4
  a = alphas(i); den = 1 - (2 * a * t).^2;
  sing = abs(den) < 1e-10;
  RC(i, :) = sincf(t) .* cos(pi * a * t) ./ (den + sing);
  if a > 0, RC(i, sing) = pi / 4 * sincf(1 / (2 * a)); end
end

fprintf('Raised cosine samples at t = 0, T, 2T, 3T (zero ISI at multiples of T):\n');
for i = 1:4
  a = alphas(i); h = RC(i, :);
  fprintf('  alpha = %.2f: %s   bandwidth = %.3f/T\n', a, ...
          mat2str(round(h(span * sps + 1 + (0:3) * sps) * 1e4) / 1e4), (1 + a) / 2);
end

% Root raised cosine (closed form), alpha = 0.35
a = 0.35;
rrc = zeros(size(t));
for k = 1:numel(t)
  x = t(k);
  if x == 0
    rrc(k) = 1 - a + 4 * a / pi;
  elseif abs(abs(4 * a * x) - 1) < 1e-10
    rrc(k) = a / sqrt(2) * ((1 + 2 / pi) * sin(pi / (4 * a)) + (1 - 2 / pi) * cos(pi / (4 * a)));
  else
    rrc(k) = (sin(pi * x * (1 - a)) + 4 * a * x * cos(pi * x * (1 + a))) / (pi * x * (1 - (4 * a * x)^2));
  end
end
rrc = rrc / sqrt(sum(rrc.^2));                % unit energy
both = conv(rrc, rrc);                        % transmit RRC followed by receive RRC
c = (numel(both) + 1) / 2;
fprintf('\nRRC (alpha = %.2f) convolved with itself at t = 0, T, 2T, 3T: %s\n', a, ...
        mat2str(round(both(c + (0:3) * sps) * 1e3) / 1e3));
fprintf('RRC alone at t = T, 2T: %s (not zero: RRC alone is not a Nyquist pulse)\n', ...
        mat2str(round(rrc(span * sps + 1 + [1 2] * sps) / max(rrc) * 1e3) / 1e3));

% ISI with random symbols: sample the shaped signal at symbol instants
randn('seed', 6); rand('seed', 6);
sym = 2 * (rand(1, 200) > 0.5) - 1;
up = zeros(1, numel(sym) * sps); up(1:sps:end) = sym;
pulses = {ones(1, sps), RC(3, :), both};
pn = {'rectangular (matched)', 'raised cosine 0.5', 'RRC+RRC 0.35'};
for k = 1:3
  p = pulses{k};
  if k == 1, y = conv(conv(up, p), p) / sps; d = sps;     % rect tx and matched rect rx
  else, y = conv(up, p); d = (numel(p) + 1) / 2; end
  smp = y(d + (0:numel(sym) - 1) * sps);
  smp = smp / mean(smp .* sym);
  fprintf('%-22s worst-case ISI distortion at sampling instants: %.4f\n', pn{k}, max(abs(smp - sym)));
end
fprintf('Sinc (alpha = 0) has the narrowest band 1/(2T) but slowly decaying tails.\n');
