% Course: CSC332 Image Processing
% Unit 2: Spatial operations - median, min and max (order-statistic) filters
% Median removes salt-and-pepper noise while keeping edges; max removes pepper,
% min removes salt. Compared with the 3x3 mean filter.
% Run: octave --no-gui --quiet ip_order_statistic_filters.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

rand('seed', 5);
f = 60 * ones(14, 32); f(3:12, 6:26) = 190;
g = f; u = rand(size(f));
g(u < 0.08) = 0;                         % pepper
g(u > 0.92) = 255;                       % salt
fprintf('Salt-and-pepper corrupted (%d noisy pixels):\n', nnz(g ~= f)); disp(art(g));

[M, N] = size(g);
gp = g([1 1:M M], [1 1:N N]);
med = zeros(M, N); mn = med; mx = med; avg = med;
for x = 1:M
  for y = 1:N
    w = gp(x:x + 2, y:y + 2); w = sort(w(:));
    med(x, y) = w(5);                    % middle of the 9 sorted values
    mn(x, y) = w(1); mx(x, y) = w(9); avg(x, y) = mean(w);
  end
end
res = {avg, med, mn, mx};
nm = {'mean', 'median', 'min', 'max'};
for k = 1:4
  r = res{k};
  fprintf('\n3x3 %s filter: MSE %.1f, wrong pixels %d\n', nm{k}, ...
          mean((r(:) - f(:)).^2), nnz(abs(r - f) > 1));
  disp(art(r));
end
