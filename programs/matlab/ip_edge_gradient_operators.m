% Course: CSC332 Image Processing
% Unit 6: Edge detection - gradient operators (Roberts, Prewitt, Sobel)
% gx, gy from each operator; magnitude M = sqrt(gx^2 + gy^2) (or |gx| + |gy|),
% direction alpha = atan2(gy, gx); thresholding M gives an edge map.
% Run: octave --no-gui --quiet ip_edge_gradient_operators.m   (or run in MATLAB)

show = @(B) disp(char('.' + B * ('#' - '.')));
[X, Y] = meshgrid(1:30, 1:14);
randn('seed', 1);
f = 50 + 150 * ((X - 15).^2 / 64 + (Y - 7.5).^2 / 25 <= 1) + 5 * randn(14, 30);
corr2d = @(I, w) conv2(I, rot90(w, 2), 'same');

ops.roberts = {[-1 0; 0 1], [0 -1; 1 0]};
ops.prewitt = {[-1 -1 -1; 0 0 0; 1 1 1], [-1 0 1; -1 0 1; -1 0 1]};
ops.sobel   = {[-1 -2 -1; 0 0 0; 1 2 1], [-1 0 1; -2 0 2; -1 0 1]};
names = fieldnames(ops);
for k = 1:numel(names)
  w = ops.(names{k});
  gx = corr2d(f, w{1}); gy = corr2d(f, w{2});
  Mg = sqrt(gx.^2 + gy.^2);
  Mg([1 end], :) = 0; Mg(:, [1 end]) = 0;
  T = 0.35 * max(Mg(:));
  fprintf('\n%s: gx mask %s, gy mask %s\n', names{k}, mat2str(w{1}), mat2str(w{2}));
  fprintf('max |grad| %.1f, threshold %.1f, edge pixels %d\n', max(Mg(:)), T, nnz(Mg > T));
  show(Mg > T);
end
% Direction at a few edge points for Sobel (edge normal)
[r, c] = deal([8 2 8 13], [8 15 23 15]);
fprintf('\nSobel gradient direction (degrees) at left/top/right/bottom of the ellipse:\n');
for i = 1:4
  fprintf('  (%2d,%2d): %7.1f\n', r(i), c(i), atan2d(gy(r(i), c(i)), gx(r(i), c(i))));
end
