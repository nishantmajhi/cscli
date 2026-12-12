% Course: CSC332 Image Processing
% Unit 2/3: High-frequency emphasis and frequency-domain Laplacian / high-boost
% H_hfe = a + b * H_hp (a >= 0 keeps the background, b > a boosts detail);
% Laplacian in frequency: H = -4 pi^2 D^2; high-boost (A-1) + H_hp.
% Run: octave --no-gui --quiet ip_high_frequency_emphasis.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * min(max(double(I), 0), 255) / 255));

M = 32; N = 32;
[Xs, Ys] = meshgrid(1:N, 1:M);
f = 60 + 120 * ((Xs - 16).^2 + (Ys - 16).^2 < 100);
f = conv2(f([1 1 1:end end end], [1 1 1:end end end]), ones(5) / 25, 'valid');  % soft disc
[V, U] = meshgrid(0:N-1, 0:M-1);
D = sqrt((U - M/2).^2 + (V - N/2).^2);
F = fftshift(fft2(f));
Hhp = 1 - exp(-D.^2 / (2 * 4^2));                  % Gaussian high-pass, D0 = 4

g = real(ifft2(ifftshift(Hhp .* F)));
fprintf('Plain high-pass: mean %.2f (background lost)\n', mean(g(:)));
for ab = [0.5 2; 1 1.5]'
  a = ab(1); b = ab(2);
  g = real(ifft2(ifftshift((a + b * Hhp) .* F)));
  fprintf('HFE a = %.1f, b = %.1f: mean %.1f, edge slope %.1f (input %.1f)\n', ...
          a, b, mean(g(:)), max(abs(diff(g(16, :)))), max(abs(diff(f(16, :)))));
end
disp('High-frequency emphasis a = 1, b = 1.5:'); disp(art(g));

A = 1.6;
g = real(ifft2(ifftshift(((A - 1) + Hhp) .* F)));
fprintf('High-boost A = %.1f in frequency: mean %.1f\n', A, mean(g(:)));

% Laplacian in the frequency domain, scaled, then g = f - lap
Hlap = -4 * pi^2 * ((U - M/2).^2 / M^2 + (V - N/2).^2 / N^2);
lap = real(ifft2(ifftshift(Hlap .* F)));
lap = lap / max(abs(lap(:))) * 60;
g = f - lap;
fprintf('Frequency Laplacian sharpening: edge slope %.1f (input %.1f)\n', ...
        max(abs(diff(g(16, :)))), max(abs(diff(f(16, :)))));
disp(art(g));
