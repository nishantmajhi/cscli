% Course: CSC332 Image Processing
% Unit 6: Hough transform for line detection
% Each edge point (x,y) votes for all (rho, theta) with
% rho = x cos(theta) + y sin(theta); peaks in the accumulator are lines,
% even when the lines are broken or the points are noisy.
% Run: octave --no-gui --quiet ip_hough_lines.m   (or run in MATLAB)

rand('seed', 6);
M = 40; N = 40;
B = false(M, N);
for x = 1:N, if mod(x, 7) ~= 0, B(30, x) = true; end, end   % broken horizontal line y = 30
for t = 1:40, B(t, t) = true; end                            % diagonal line
B(rand(M, N) < 0.02) = true;                                 % random edge noise
[yy, xx] = find(B); x = xx - 1; y = yy - 1;                  % 0-based coordinates
fprintf('%d edge points (two lines + noise); x = column, y = row, 0-based\n', numel(x));

thetas = -90:1:89;
D = ceil(hypot(M, N));
rhos = -D:D;
H = zeros(numel(rhos), numel(thetas));
for k = 1:numel(x)
  r = round(x(k) * cosd(thetas) + y(k) * sind(thetas));     % one sinusoid per point
  idx = sub2ind(size(H), r + D + 1, 1:numel(thetas));
  H(idx) = H(idx) + 1;
end
fprintf('Accumulator %d x %d, max votes %d\n', size(H, 1), size(H, 2), max(H(:)));

% Find the two strongest peaks with non-maximum suppression in a window
Hs = H;
for p = 1:2
  [v, i] = max(Hs(:)); [ri, ti] = ind2sub(size(Hs), i);
  rho = rhos(ri); th = thetas(ti);
  fprintf('Peak %d: %d votes at rho = %d, theta = %d deg -> ', p, v, rho, th);
  if abs(sind(th)) > 1e-9
    fprintf('y = %.2f x + %.2f\n', -cosd(th) / sind(th), rho / sind(th));
  else
    fprintf('x = %d\n', rho);
  end
  Hs(max(ri-5, 1):min(ri+5, end), max(ti-5, 1):min(ti+5, end)) = 0;
end
