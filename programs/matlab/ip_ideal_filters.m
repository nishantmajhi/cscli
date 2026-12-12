% Course: CSC332 Image Processing
% Unit 3: Smoothing and sharpening frequency-domain filters - ideal low/high pass
% G(u,v) = H(u,v) F(u,v): ideal LPF H = 1 if D(u,v) <= D0 else 0, HPF = 1 - LPF.
% Shows the fraction of power kept and the ringing produced by the sharp cut-off.
% Run: octave --no-gui --quiet ip_ideal_filters.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * min(max(double(I), 0), 255) / 255));

M = 32; N = 32;
f = 30 * ones(M, N); f(9:24, 9:24) = 220;         % bright square
[V, U] = meshgrid(0:N-1, 0:M-1);
D = sqrt((U - M/2).^2 + (V - N/2).^2);             % distance from centre
F = fftshift(fft2(f));                              % centred spectrum
Ptotal = sum(abs(F(:)).^2);

for D0 = [3 6 10]
  H = double(D <= D0);
  g = real(ifft2(ifftshift(H .* F)));
  alpha = 100 * sum(sum(abs(H .* F).^2)) / Ptotal;
  fprintf('\nIdeal LPF D0 = %2d: %.2f%% of power kept; row 16 overshoot max %.1f, min %.1f\n', ...
          D0, alpha, max(g(16, :)), min(g(16, :)));
  disp(art(g(5:28, :)));
end

D0 = 6; H = double(D > D0);                        % ideal high-pass
g = real(ifft2(ifftshift(H .* F)));
fprintf('\nIdeal HPF D0 = %d: output mean %.2f (DC removed), edges kept\n', D0, mean(g(:)));
disp(art(abs(g(5:28, :)) * 2));
disp('Ideal filter profile along u (row through centre):');
fprintf('%d', D(M/2+1, :) <= D0); fprintf('\n');
