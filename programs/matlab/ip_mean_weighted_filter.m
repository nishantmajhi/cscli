% Course: CSC332 Image Processing
% Unit 2: Spatial operations - averaging (box) and weighted-average low-pass filters
% Correlates the image with a 3x3 mask by explicit loops (replicate padding),
% showing how smoothing removes Gaussian noise in flat areas but blurs edges.
% Run: octave --no-gui --quiet ip_mean_weighted_filter.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * min(max(double(I), 0), 255) / 255));

randn('seed', 4);
f = 40 * ones(16, 32); f(4:13, 8:24) = 200;          % clean image
g = f + 25 * randn(size(f));                          % noisy image
disp('Noisy input:'); disp(art(g));

% Pixels next to the object border, where blurring causes error
obj = double(f > 100);
cnt = conv2(obj, ones(3), 'same');
edge = cnt > 0 & cnt < 9;

ints  = {ones(3), [1 2 1; 2 4 2; 1 2 1]};      % integer masks
divs  = [9 16];                                  % divided by the sum of weights
names = {'3x3 box average', '3x3 weighted average'};
[M, N] = size(g);
for k = 1:2
  w = ints{k} / divs(k);
  gp = g([1 1:M M], [1 1:N N]);                      % replicate border by 1 pixel
  out = zeros(M, N);
  for x = 1:M
    for y = 1:N
      region = gp(x:x + 2, y:y + 2);
      out(x, y) = sum(sum(w .* region));             % g(x,y) = sum w(s,t) f(x+s,y+t)
    end
  end
  fprintf('\n%s mask (x 1/%d):\n', names{k}, divs(k)); disp(ints{k});
  e = (out - f).^2; e0 = (g - f).^2;
  fprintf('MSE in flat areas: noisy %.1f -> filtered %.1f (noise reduced)\n', ...
          mean(e0(~edge)), mean(e(~edge)));
  fprintf('MSE near edges:    noisy %.1f -> filtered %.1f (edges blurred)\n', ...
          mean(e0(edge)), mean(e(edge)));
  disp(art(out));
end
% conv2 is core MATLAB/Octave and gives the same result in the interior
fprintf('Weighted result equals conv2 in the interior: %d\n', ...
        max(max(abs(out(2:end-1, 2:end-1) - conv2(g, [1 2 1; 2 4 2; 1 2 1] / 16, 'valid')))) < 1e-9);
