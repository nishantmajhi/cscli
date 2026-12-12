% Course: CSC331 Wireless Networking
% Unit 7.2.2: Smart antenna techniques - uniform linear array beamforming
% Array factor AF(theta) = sum_n w_n* e^{j 2 pi d n sin(theta)/lambda} for an
% 8-element, half-wavelength array; steering the main beam electronically,
% and a null-steering (interference-cancelling) beamformer.
% Run: octave --no-gui --quiet wn_smart_antenna_beamforming.m   (or run in MATLAB)

Nel = 8; d = 0.5;                               % elements, spacing in wavelengths
n = (0:Nel-1)';
a = @(th) exp(1j * 2 * pi * d * n * sind(th));  % steering vector
theta = -90:1:90;

for steer = [0 30]
  w = a(steer) / Nel;                           % phase-only (delay-and-sum) weights
  AF = abs(w' * a(theta));
  AFdB = 20 * log10(max(AF / max(AF), 0.01));   % floor at -40 dB for display
  [~, ipk] = max(AF);
  hp = theta(AFdB >= -3);
  fprintf('Steered to %2d deg: peak at %d deg, 3-dB beamwidth %d deg, gain %.1f dB\n', ...
          steer, theta(ipk), max(hp) - min(hp) + 1, 10 * log10(Nel));
  sl = AFdB; sl(abs(theta - steer) < 16) = -inf;
  fprintf('  highest sidelobe %.1f dB\n', max(sl));
  % coarse text pattern every 10 degrees
  for th = -90:10:90
    v = AFdB(theta == th);
    fprintf('  %4d deg |%s %.1f dB\n', th, repmat('#', 1, max(0, round((v + 40) / 2))), v);
  end
end

% Null steering: keep gain 1 towards the user (10 deg), zero towards an
% interferer (-40 deg): solve [a(10) a(-40)]' w = [1; 0] (minimum-norm)
A = [a(10) a(-40)];
w = A / (A' * A) * [1; 0];
fprintf('\nNull-steering beamformer: |AF(10)| = %.3f, |AF(-40)| = %.2e\n', ...
        abs(w' * a(10)), abs(w' * a(-40)));
% SINR improvement with a strong interferer
Pi = 100; N0 = 0.1;
w0 = a(10) / Nel;
for k = 1:2
  if k == 1, ww = w0; nm = 'delay-and-sum'; else, ww = w; nm = 'null-steering'; end
  S = abs(ww' * a(10))^2; I = Pi * abs(ww' * a(-40))^2; Nn = N0 * norm(ww)^2;
  fprintf('%-14s SINR = %.1f dB\n', nm, 10 * log10(S / (I + Nn)));
end
