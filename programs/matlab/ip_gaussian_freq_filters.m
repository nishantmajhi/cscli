% Course: CSC332 Image Processing
% Unit 3: Gaussian low-pass and high-pass filters in the frequency domain
% H_LP = exp(-D^2 / (2 D0^2)), H_HP = 1 - H_LP. The inverse transform of a
% Gaussian is a Gaussian, so there is no ringing; compares with ideal LPF.
% Run: octave --no-gui --quiet ip_gaussian_freq_filters.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * min(max(double(I), 0), 255) / 255));

M = 32; N = 32;
f = 30 * ones(M, N); f(9:24, 9:24) = 220;
[V, U] = meshgrid(0:N-1, 0:M-1);
D = sqrt((U - M/2).^2 + (V - N/2).^2);
F = fftshift(fft2(f));

D0 = 5;
Hg = exp(-D.^2 / (2 * D0^2));
Hi = double(D <= D0);
gg = real(ifft2(ifftshift(Hg .* F)));
gi = real(ifft2(ifftshift(Hi .* F)));
fprintf('D0 = %d. At D = D0 the Gaussian LPF is %.3f (= e^-0.5)\n', D0, exp(-0.5));
fprintf('Row 16, columns 1-8 (flat background should stay near 30):\n');
fprintf('  ideal    %s\n', mat2str(round(gi(16, 1:8))));
fprintf('  gaussian %s\n', mat2str(round(gg(16, 1:8))));
fprintf('Ringing (undershoot below 30): ideal %.1f, gaussian %.1f\n', ...
        30 - min(gi(:)), 30 - min(gg(:)));
disp('Gaussian low-pass result:'); disp(art(gg(5:28, :)));

g = real(ifft2(ifftshift((1 - Hg) .* F)));
fprintf('Gaussian high-pass: mean %.2f, max |g| %.1f at the edges\n', mean(g(:)), max(abs(g(:))));
disp(art(abs(g(5:28, :)) * 2));

% Spatial-domain equivalent: the LPF corresponds to a Gaussian kernel
h = real(fftshift(ifft2(ifftshift(Hg))));
fprintf('Spatial kernel sums to %.3f; centre row: %s\n', sum(h(:)), ...
        mat2str(round(h(M/2+1, N/2-2:N/2+4) / max(h(:)) * 100) / 100));
