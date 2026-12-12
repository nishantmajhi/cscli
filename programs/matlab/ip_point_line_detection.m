% Course: CSC332 Image Processing
% Unit 6: Detection of discontinuities - point and line detection
% Point: Laplacian-type mask [-1 -1 -1; -1 8 -1; -1 -1 -1], |R| >= T.
% Lines: four 3x3 masks (horizontal, +45, vertical, -45); the mask with the
% strongest response gives the line direction at each pixel.
% Run: octave --no-gui --quiet ip_point_line_detection.m   (or run in MATLAB)

f = 50 * ones(15, 15);
f(4, 4) = 200; f(11, 12) = 220;                 % isolated points
f(8, :) = 120;                                  % horizontal line
for k = 1:15, f(k, 16 - k) = 120; end           % +45 degree line
corr3 = @(I, w) conv2(I, rot90(w, 2), 'same');  % correlation via conv2

wp = [-1 -1 -1; -1 8 -1; -1 -1 -1];
R = abs(corr3(f, wp)); R([1 end], :) = 0; R(:, [1 end]) = 0;
T = 0.75 * max(R(:));
[r, c] = find(R >= T);
fprintf('Point detection (T = %.0f): points at %s\n', T, mat2str([r c]));

W = {[-1 -1 -1; 2 2 2; -1 -1 -1], [-1 -1 2; -1 2 -1; 2 -1 -1], ...
     [-1 2 -1; -1 2 -1; -1 2 -1], [2 -1 -1; -1 2 -1; -1 -1 2]};
names = {'horizontal', '+45', 'vertical', '-45'};
Rs = zeros([size(f) 4]);
for k = 1:4, Rs(:, :, k) = corr3(f, W{k}); end
for k = 1:4
  Rk = Rs(:, :, k); Rk([1 end], :) = 0; Rk(:, [1 end]) = 0;
  fprintf('\n%s mask: %d pixels with response >= %d\n', names{k}, nnz(Rk >= 400), 400);
  disp(char('.' + (Rk >= 400) * ('#' - '.')));
end
