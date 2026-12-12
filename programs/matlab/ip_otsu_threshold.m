% Course: CSC332 Image Processing
% Unit 6: Thresholding - Otsu's optimum global threshold
% For every k: P1(k) = cumulative probability, m(k) = cumulative mean,
% between-class variance sB^2 = (mG P1 - m)^2 / (P1 (1 - P1)); choose k* that
% maximizes it. Reports the separability measure eta = sB^2 / sG^2.
% Run: octave --no-gui --quiet ip_otsu_threshold.m   (or run in MATLAB)

show = @(B) disp(char('.' + B * ('#' - '.')));
randn('seed', 9);
[X, Y] = meshgrid(1:36, 1:14);
obj = (X - 18).^2 / 100 + (Y - 7.5).^2 / 25 <= 1;
f = round(min(max(90 + 70 * obj + 18 * randn(size(obj)), 0), 255));

p = accumarray(f(:) + 1, 1, [256 1])' / numel(f);
P1 = cumsum(p);
m = cumsum((0:255) .* p);
mG = m(end);
sB2 = (mG * P1 - m).^2 ./ (P1 .* (1 - P1));
sB2(~isfinite(sB2)) = 0;
kmax = find(sB2 == max(sB2)); kstar = mean(kmax) - 1;   % average if several maxima
sG2 = sum(((0:255) - mG).^2 .* p);
fprintf('Global mean mG = %.2f, global variance %.2f\n', mG, sG2);
fprintf('Otsu threshold k* = %.1f, max between-class variance %.2f\n', kstar, max(sB2));
fprintf('Separability eta = %.3f (1 = perfectly bimodal)\n', max(sB2) / sG2);
seg = f > kstar;
fprintf('Misclassified pixels: %d of %d\n', nnz(seg ~= obj), numel(f));
show(seg);
fprintf('\nBetween-class variance at a few thresholds:\n');
for k = 60:20:180, fprintf('  k = %3d: %.2f\n', k, sB2(k + 1)); end
