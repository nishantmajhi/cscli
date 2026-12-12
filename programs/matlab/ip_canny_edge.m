% Course: CSC332 Image Processing
% Unit 6: Edge detection - the Canny edge detector, step by step
% 1) Gaussian smoothing  2) Sobel gradient magnitude and angle
% 3) non-maximum suppression across the edge  4) double threshold and
% hysteresis (weak edges kept only when connected to strong ones).
% Run: octave --no-gui --quiet ip_canny_edge.m   (or run in MATLAB)

show = @(B) disp(char('.' + B * ('#' - '.')));
randn('seed', 2);
[X, Y] = meshgrid(1:36, 1:18);
f = 60 + 120 * ((X - 12).^2 + (Y - 9).^2 <= 36) + 70 * (X > 24 & Y > 4 & Y < 15);
f = f + 8 * randn(size(f));

% 1) Gaussian 5x5, sigma = 1
[gx5, gy5] = meshgrid(-2:2); G = exp(-(gx5.^2 + gy5.^2) / 2); G = G / sum(G(:));
s = conv2(f, G, 'same');
% 2) Sobel gradients
gx = conv2(s, [1 0 -1; 2 0 -2; 1 0 -1], 'same');
gy = conv2(s, [1 2 1; 0 0 0; -1 -2 -1], 'same');
Mg = hypot(gx, gy); Mg([1:2 end-1:end], :) = 0; Mg(:, [1:2 end-1:end]) = 0;
ang = mod(atan2d(gy, gx), 180);
% 3) Non-maximum suppression: compare with the two neighbours along the gradient
Z = zeros(size(Mg));
for i = 2:size(Mg, 1) - 1
  for j = 2:size(Mg, 2) - 1
    a = ang(i, j);
    if a < 22.5 || a >= 157.5, n1 = Mg(i, j-1); n2 = Mg(i, j+1);       % 0 deg
    elseif a < 67.5,           n1 = Mg(i-1, j-1); n2 = Mg(i+1, j+1);   % 45 deg (rows grow downwards)
    elseif a < 112.5,          n1 = Mg(i-1, j); n2 = Mg(i+1, j);       % 90 deg
    else,                      n1 = Mg(i+1, j-1); n2 = Mg(i-1, j+1);   % 135 deg
    end
    if Mg(i, j) >= n1 && Mg(i, j) >= n2, Z(i, j) = Mg(i, j); end
  end
end
fprintf('Gradient > 0.2 max before NMS: %d pixels, after NMS: %d pixels\n', ...
        nnz(Mg > 0.2 * max(Mg(:))), nnz(Z > 0.2 * max(Mg(:))));
% 4) Double threshold + hysteresis
TH = 0.4 * max(Z(:)); TL = 0.15 * max(Z(:));
strong = Z >= TH; weak = Z >= TL & ~strong;
E = strong;
changed = true;
while changed                                     % grow strong edges into weak ones
  grow = weak & (conv2(double(E), ones(3), 'same') > 0) & ~E;
  changed = any(grow(:)); E = E | grow;
end
fprintf('Strong %d, weak %d, final edges %d (weak pixels kept: %d)\n', ...
        nnz(strong), nnz(weak), nnz(E), nnz(E & weak));
disp('Thresholded gradient without NMS (thick edges):'); show(Mg > TL);
disp('Canny edges (thin, connected):'); show(E);
