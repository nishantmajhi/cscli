% Course: CSC332 Image Processing
% Colour image processing: pseudocolour by intensity slicing and colour transforms,
% plus full-colour processing (per-channel smoothing, histogram equalization
% of the intensity only so the hues do not change).
% Run: octave --no-gui --quiet ip_pseudocolor.m   (or run in MATLAB)

% Grey "thermal" image: a hot spot on a cool background
[X, Y] = meshgrid(1:30, 1:12);
f = round(255 * exp(-((X - 20).^2 / 40 + (Y - 6).^2 / 10))) + round(30 * X / 30);
f = min(f, 255);

% Intensity slicing into 4 colour bands
edges = [0 64 128 192 256];
palette = [0 0 1; 0 1 0; 1 1 0; 1 0 0];       % blue, green, yellow, red
pname = 'BGYR';
band = zeros(size(f));
for k = 1:4, band(f >= edges(k) & f < edges(k+1)) = k; end
rgb = reshape(palette(band(:), :), [size(f) 3]);
disp('Intensity slices (B = 0-63, G = 64-127, Y = 128-191, R = 192-255):');
for r = 1:size(f, 1), fprintf('  %s\n', pname(band(r, :))); end
fprintf('Pixels per slice: %s; RGB image size %s\n', mat2str(accumarray(band(:), 1)'), mat2str(size(rgb)));

% Grey-level to colour transformation: three different functions of f
Rch = f / 255; Gch = abs(sin(pi * f / 255)); Bch = 1 - f / 255;
fprintf('Transform at f = 0, 128, 255: R %s, G %s, B %s\n', ...
        mat2str(round([0 128 255] / 255 * 100) / 100), mat2str(round(sin(pi * [0 128 255] / 255) * 100) / 100), ...
        mat2str(1 - [0 128 255] / 255, 2));

% Full colour: equalize the intensity I = (R+G+B)/3 only, then rescale channels
rand('seed', 2);
img = cat(3, 0.3 + 0.1 * rand(8), 0.2 + 0.05 * rand(8), 0.1 + 0.05 * rand(8));  % dark brownish
I = mean(img, 3);
[~, order] = sort(I(:)); Ieq = zeros(size(I)); Ieq(order) = (1:numel(I)) / numel(I);
Ieq = 0.6 * Ieq;                                 % keep below 1 so no channel clips
out = img .* repmat(Ieq ./ I, [1 1 3]);          % scale R, G, B by the same factor
ratio_in = img(:, :, 1) ./ img(:, :, 2); ratio_out = out(:, :, 1) ./ out(:, :, 2);
fprintf('Mean intensity %.3f -> %.3f; R/G ratio (hue) changed by at most %.2e\n', ...
        mean(I(:)), mean(mean(mean(out, 3))), max(abs(ratio_in(:) - ratio_out(:))));
% Per-channel 3x3 smoothing of a colour image
sm = zeros(size(img));
for c = 1:3, sm(:, :, c) = conv2(img(:, :, c), ones(3) / 9, 'same'); end
fprintf('Per-channel smoothing: channel std before %s, after %s\n', ...
        mat2str(round(squeeze(std(reshape(img(2:7, 2:7, :), [], 3))) * 1000) / 1000), ...
        mat2str(round(squeeze(std(reshape(sm(2:7, 2:7, :), [], 3))) * 1000) / 1000));
