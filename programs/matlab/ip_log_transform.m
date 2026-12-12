% Course: CSC332 Image Processing
% Unit 2: Point operations - log transformation s = c log(1 + r)
% Compresses a large dynamic range (e.g. a Fourier spectrum) into 0..255;
% c = 255 / log(1 + max(r)). Also shows the inverse-log (exponential) map.
% Run: octave --no-gui --quiet ip_log_transform.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

% Fourier magnitude of a small square has huge dynamic range
f = zeros(32); f(13:20, 13:20) = 1;
F = abs(fftshift(fft2(f)));
fprintf('Spectrum range: %.4f to %.1f\n', min(F(:)), max(F(:)));

lin = uint8(255 * F / max(F(:)));                 % plain linear scaling
c = 255 / log(1 + max(F(:)));
s = uint8(c * log(1 + F));
fprintf('c = 255/log(1 + %.1f) = %.4f\n', max(F(:)), c);
disp('Linear scaling (only the DC peak is visible):'); disp(art(lin));
disp('Log transformed (side lobes become visible):'); disp(art(s));

r = 0:32:255; r(end + 1) = 255;
cl = 255 / log(256);
fprintf('\n   r  log  inverse-log\n');
for v = r
  fprintf('%4d %4d %4d\n', v, round(cl * log(1 + v)), round(exp(v / cl) - 1));
end
