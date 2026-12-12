% Course: CSC332 Image Processing
% Unit 2: Spatial high-pass, unsharp masking and high-boost filtering
% High-pass = f - lowpass(f); unsharp masking g = f + k*(f - blur) with k = 1;
% high-boost uses k > 1 (equivalently A*f - lowpass(f) with A > 1).
% Run: octave --no-gui --quiet ip_high_boost_unsharp.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * min(max(double(I), 0), 255) / 255));

[X, Y] = meshgrid(1:32, 1:12);
f = 70 + 100 * ((X - 16).^2 / 100 + (Y - 6.5).^2 / 16 < 1);
f = conv2(f, ones(3) / 9, 'same'); f([1 end], :) = 70; f(:, [1 end]) = 70;
disp('Soft input:'); disp(art(f));

blur = conv2(f([1 1:end end], [1 1:end end]), ones(3) / 9, 'valid');
hp = f - blur;                                   % spatial high-pass (detail)
fprintf('High-pass mask = identity - box (x 1/9):\n');
disp(round(9 * ([0 0 0; 0 1 0; 0 0 0] - ones(3) / 9)));
fprintf('High-pass range [%.1f, %.1f] (zero in flat areas)\n', min(hp(:)), max(hp(:)));

g = min(max(f + 1 * hp, 0), 255);                % unsharp masking, k = 1
fprintf('\nUnsharp masking (k = 1): row 6 profile %s\n', mat2str(round(g(6, 3:12))));
disp(art(g));
for k = [2 4]
  g = min(max(f + k * hp, 0), 255);              % high-boost: k > 1
  fprintf('\nHigh-boost k = %d: row 6 profile %s\n', k, mat2str(round(g(6, 3:12))));
  disp(art(g));
end
fprintf('Input row 6 profile:            %s\n', mat2str(round(f(6, 3:12))));

% Older textbook form: high-boost = A f - lowpass = (A-1) f + high-pass;
% its mask has centre 9A-1 and -1 elsewhere (divided by 9)
A = 1.5; w = -ones(3); w(2, 2) = 9 * A - 1;
fprintf('High-boost mask for A = 1.5 (x 1/9):\n'); disp(w);
