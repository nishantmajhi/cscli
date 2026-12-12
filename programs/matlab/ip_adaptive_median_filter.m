% Course: CSC332 Image Processing
% Unit 4: Restoration filters - adaptive median filter
% Level A: if zmin < zmed < zmax go to level B else grow the window (up to Smax);
% Level B: output zxy if zmin < zxy < zmax else zmed. Handles dense impulse
% noise better than a fixed 3x3 median and keeps more detail.
% Run: octave --no-gui --quiet ip_adaptive_median_filter.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

rand('seed', 8);
[X, Y] = meshgrid(1:32, 1:16);
f = 60 + 120 * (mod(floor((X - 1) / 8) + floor((Y - 1) / 8), 2) == 0);   % checkerboard
g = f; r = rand(size(f));
g(r < 0.2) = 0; g(r > 0.8) = 255;                           % 40% impulse noise
disp('Input with 40% salt-and-pepper:'); disp(art(g));

[M, N] = size(g); Smax = 7; pad = (Smax - 1) / 2;
gp = g([ones(1, pad) 1:M M * ones(1, pad)], [ones(1, pad) 1:N N * ones(1, pad)]);
fixed = zeros(M, N); adapt = zeros(M, N);
for x = 1:M
  for y = 1:N
    cx = x + pad; cy = y + pad;
    w3 = gp(cx-1:cx+1, cy-1:cy+1); fixed(x, y) = median(w3(:));
    S = 3; zxy = gp(cx, cy);
    while true
      h = (S - 1) / 2; w = gp(cx-h:cx+h, cy-h:cy+h); w = w(:);
      zmin = min(w); zmax = max(w); zmed = median(w);
      if zmin < zmed && zmed < zmax                      % level A passed
        if zmin < zxy && zxy < zmax, adapt(x, y) = zxy;  % level B
        else, adapt(x, y) = zmed; end
        break;
      end
      S = S + 2;
      if S > Smax, adapt(x, y) = zmed; break; end
    end
  end
end
fprintf('3x3 median:      MSE %.1f\n', mean((fixed(:) - f(:)).^2)); disp(art(fixed));
fprintf('Adaptive median: MSE %.1f\n', mean((adapt(:) - f(:)).^2)); disp(art(adapt));
