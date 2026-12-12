% Course: CSC332 Image Processing
% Unit 6: Region-oriented segmentation - region growing from seeds
% Starting from seed pixels, 8-connected neighbours are added while
% |f(q) - mean(region)| <= T. Each seed grows into one labelled region.
% Run: octave --no-gui --quiet ip_region_growing.m   (or run in MATLAB)

randn('seed', 10);
[X, Y] = meshgrid(1:36, 1:14);
f = 40 * ones(14, 36);
f((X - 9).^2 + (Y - 7).^2 <= 25) = 150;          % disc
f(abs(X - 25) <= 6 & abs(Y - 7) <= 4) = 220;      % bright rectangle
f(abs(X - 25) <= 2 & abs(Y - 7) <= 1) = 120;      % darker hole inside it
f = f + 6 * randn(size(f));

seeds = [7 9; 4 22; 2 2];                         % (row, col)
T = 25;
L = zeros(size(f));
for s = 1:size(seeds, 1)
  queue = seeds(s, :); L(seeds(s, 1), seeds(s, 2)) = s;
  total = f(seeds(s, 1), seeds(s, 2)); n = 1;
  while ~isempty(queue)
    p = queue(1, :); queue(1, :) = [];
    for dr = -1:1
      for dc = -1:1
        q = p + [dr dc];
        if any(q < 1) || q(1) > size(f, 1) || q(2) > size(f, 2), continue; end
        if L(q(1), q(2)) == 0 && abs(f(q(1), q(2)) - total / n) <= T
          L(q(1), q(2)) = s; total = total + f(q(1), q(2)); n = n + 1;
          queue(end+1, :) = q; %#ok<AGROW>
        end
      end
    end
  end
  fprintf('Seed %d at (%d,%d): region of %d pixels, mean %.1f\n', s, seeds(s, :), n, total / n);
end
sym = '.ABC';
for r = 1:size(L, 1), fprintf('%s\n', sym(L(r, :) + 1)); end
fprintf('Unassigned pixels (''.''): %d (the darker hole needs its own seed)\n', nnz(L == 0));
