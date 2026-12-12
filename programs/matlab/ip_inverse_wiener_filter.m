% Course: CSC332 Image Processing
% Unit 4: Degradation model g = h * f + eta and restoration filters
% Blurs an image with a known motion PSF and adds noise, then restores it
% with the direct inverse filter, a radius-limited inverse filter and the
% Wiener filter F^ = [H* / (|H|^2 + K)] G.
% Run: octave --no-gui --quiet ip_inverse_wiener_filter.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * min(max(double(I), 0), 255) / 255));

randn('seed', 6);
M = 32; N = 32;
[Xs, Ys] = meshgrid(1:N, 1:M);
f = 40 + 180 * (abs(Xs - 16) < 6 & abs(Ys - 16) < 9) - 100 * (abs(Xs - 16) < 2 & abs(Ys - 16) < 5);
h = zeros(M, N); h(1, 1:7) = 1 / 7;                 % horizontal motion blur, 7 px
H = fft2(h);
F = fft2(f);
blurred = real(ifft2(H .* F));                      % circular blur
g = blurred + 2 * randn(M, N);                      % small additive noise
G = fft2(g);
fprintf('MSE degraded: %.1f\n', mean((g(:) - f(:)).^2));
disp('Degraded image:'); disp(art(g));

Hs = H; Hs(abs(Hs) < 1e-3) = 1e-3;                  % avoid exact division by 0
inv_full = real(ifft2(G ./ Hs));
fprintf('Direct inverse filter: MSE %.3g (noise / small H explodes)\n', mean((inv_full(:) - f(:)).^2));

[V, U] = meshgrid(0:N-1, 0:M-1);
D = sqrt(min(U, M - U).^2 + min(V, N - V).^2);       % distance from DC (uncentred)
for R = [4 8 12]
  Fh = G ./ Hs; Fh(D > R) = 0;                      % only use low frequencies
  r = real(ifft2(Fh));
  fprintf('Inverse filter limited to radius %2d: MSE %.1f\n', R, mean((r(:) - f(:)).^2));
end

best = inf;
for K = [0.001 0.01 0.05 0.1]
  W = conj(H) ./ (abs(H).^2 + K);
  r = real(ifft2(W .* G));
  e = mean((r(:) - f(:)).^2);
  fprintf('Wiener filter K = %-5g: MSE %.1f\n', K, e);
  if e < best, best = e; rb = r; Kb = K; end
end
fprintf('Best Wiener result (K = %g):\n', Kb); disp(art(rb));
