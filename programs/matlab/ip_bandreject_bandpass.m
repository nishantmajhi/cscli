% Course: CSC332 Image Processing
% Unit 4: Periodic noise reduction - band-reject and band-pass filters
% Sinusoidal interference appears as symmetric spikes in the spectrum; a
% Butterworth band-reject filter of radius D0 and width W removes them, and
% the band-pass filter (1 - H_BR) extracts the noise pattern itself.
% Run: octave --no-gui --quiet ip_bandreject_bandpass.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * min(max(double(I), 0), 255) / 255));

M = 64; N = 64;
[Xs, Ys] = meshgrid(0:N-1, 0:M-1);
f = 60 + 120 * ((Xs - 32).^2 + (Ys - 32).^2 < 200);
eta = 40 * sin(2 * pi * (10 * Xs / N + 10 * Ys / M));     % periodic noise
g = f + eta;
fprintf('MSE of noisy image: %.1f\n', mean((g(:) - f(:)).^2));

G = fftshift(fft2(g));
[V, U] = meshgrid(0:N-1, 0:M-1);
D = sqrt((U - M/2).^2 + (V - N/2).^2);
mag = abs(G); mag(M/2+1, N/2+1) = 0;
[~, idx] = max(mag(:)); [pu, pv] = ind2sub(size(mag), idx);
fprintf('Strongest non-DC spike at (u,v) offset (%d,%d), radius D = %.2f\n', ...
        pu - M/2 - 1, pv - N/2 - 1, D(pu, pv));

D0 = D(pu, pv); W = 4; n = 2;
Dz = D; Dz(Dz == D0) = D0 + 1e-6;
Hbr = 1 ./ (1 + (Dz * W ./ (Dz.^2 - D0^2)).^(2 * n));     % Butterworth band-reject
Hbp = 1 - Hbr;                                             % band-pass
fr = real(ifft2(ifftshift(Hbr .* G)));
noise_est = real(ifft2(ifftshift(Hbp .* G)));
fprintf('Band-reject (D0 = %.1f, W = %d, n = %d): MSE %.1f\n', D0, W, n, mean((fr(:) - f(:)).^2));
fprintf('Band-pass output vs true noise: correlation %.3f\n', ...
        sum(noise_est(:) .* eta(:)) / sqrt(sum(noise_est(:).^2) * sum(eta(:).^2)));
disp('Noisy (every 2nd pixel):'); disp(art(g(1:4:end, 1:2:end)));
disp('Restored:'); disp(art(fr(1:4:end, 1:2:end)));

% Ideal band-reject for comparison
Hi = double(abs(D - D0) > W / 2);
fi = real(ifft2(ifftshift(Hi .* G)));
fprintf('Ideal band-reject: MSE %.1f\n', mean((fi(:) - f(:)).^2));
