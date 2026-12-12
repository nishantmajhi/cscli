% Course: CSC332 Image Processing
% Unit 3: Butterworth low-pass and high-pass filters in the frequency domain
% H_LP = 1 / (1 + (D/D0)^(2n)), H_HP = 1 / (1 + (D0/D)^(2n)); the order n
% controls the transition sharpness (n = 1 no ringing, large n -> ideal).
% Run: octave --no-gui --quiet ip_butterworth_filters.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * min(max(double(I), 0), 255) / 255));

M = 32; N = 32;
randn('seed', 3);
f = 30 * ones(M, N); f(9:24, 9:24) = 220;
fn = f + 30 * randn(M, N);                          % noisy input
[V, U] = meshgrid(0:N-1, 0:M-1);
D = sqrt((U - M/2).^2 + (V - N/2).^2);
F = fftshift(fft2(fn));

fprintf('Filter profile H(D) for D0 = 6:\n   D   n=1    n=2    n=8\n');
for d = [0 3 6 9 12]
  fprintf('%4d %6.3f %6.3f %6.3f\n', d, 1 ./ (1 + (d / 6).^(2 * [1 2 8])));
end

D0 = 6;
for n = [1 2 8]
  H = 1 ./ (1 + (D / D0).^(2 * n));
  g = real(ifft2(ifftshift(H .* F)));
  fprintf('\nButterworth LPF n = %d: MSE vs clean %.1f, undershoot below 30: %.1f\n', ...
          n, mean((g(:) - f(:)).^2), 30 - min(g(16, :)));
end
disp(art(g(5:28, :)));

Dz = D; Dz(Dz == 0) = eps;                          % avoid divide by zero at DC
H = 1 ./ (1 + (D0 ./ Dz).^(2 * 2));
g = real(ifft2(ifftshift(H .* fftshift(fft2(f)))));
fprintf('\nButterworth HPF n = 2, D0 = %d: H(0,0) = %.3g, edges remain:\n', D0, H(M/2+1, N/2+1));
disp(art(abs(g(5:28, :)) * 2));
