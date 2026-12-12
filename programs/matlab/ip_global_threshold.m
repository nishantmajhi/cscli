% Course: CSC332 Image Processing
% Unit 6: Thresholding - basic global (iterative) threshold
% Start with T = mean, split pixels into G1 (> T) and G2 (<= T), set
% T = (m1 + m2) / 2 and repeat until T changes less than dT. Also shows the
% effect of uneven illumination, which defeats a single global threshold.
% Run: octave --no-gui --quiet ip_global_threshold.m   (or run in MATLAB)

show = @(B) disp(char('.' + B * ('#' - '.')));
randn('seed', 7);
[X, Y] = meshgrid(1:36, 1:14);
obj = ((X - 10).^2 + (Y - 7).^2 <= 20) | (abs(X - 26) <= 5 & abs(Y - 7) <= 4);
f = 70 + 100 * obj + 12 * randn(size(obj));

T = mean(f(:)); dT = 0.5; it = 0;
while true
  m1 = mean(f(f > T)); m2 = mean(f(f <= T));
  Tn = (m1 + m2) / 2; it = it + 1;
  fprintf('iteration %d: m1 = %.2f, m2 = %.2f, T = %.2f\n', it, m1, m2, Tn);
  if abs(Tn - T) < dT, T = Tn; break; end
  T = Tn;
end
seg = f > T;
fprintf('Final T = %.2f, misclassified pixels: %d of %d\n', T, nnz(seg ~= obj), numel(obj));
show(seg);

% Same scene under a strong illumination ramp
g = f .* (0.4 + 1.2 * X / 36);
T2 = mean(g(:));
for k = 1:50, T2 = (mean(g(g > T2)) + mean(g(g <= T2))) / 2; end
fprintf('\nWith uneven illumination, global T = %.1f misclassifies %d pixels:\n', T2, nnz((g > T2) ~= obj));
show(g > T2);
% Local fix: threshold each half separately
loc = false(size(g));
for cols = {1:18, 19:36}
  part = g(:, cols{1}); t = mean(part(:));
  for k = 1:50, t = (mean(part(part > t)) + mean(part(part <= t))) / 2; end
  loc(:, cols{1}) = part > t;
end
fprintf('Thresholding each half separately (variable threshold): %d errors\n', nnz(loc ~= obj));
