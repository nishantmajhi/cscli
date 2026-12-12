% Course: CSC332 Image Processing
% Unit 6: Region-oriented segmentation - region splitting and merging (quadtree)
% Split any block where the predicate P(R) = (max - min <= T) is false into
% four quadrants; then merge adjacent leaf blocks whose union satisfies P.
% Run: octave --no-gui --quiet ip_split_merge.m   (or run in MATLAB)

randn('seed', 4);
n = 16;
[X, Y] = meshgrid(1:n);
f = 50 * ones(n);
f((X - 6).^2 + (Y - 10).^2 <= 16) = 180;
f(2:6, 10:15) = 120;
f = round(f + 3 * randn(n));
T = 20;

% Split: process a stack of blocks [row col size]
stack = [1 1 n]; leaves = zeros(0, 3);
while ~isempty(stack)
  b = stack(end, :); stack(end, :) = [];
  blk = f(b(1):b(1)+b(3)-1, b(2):b(2)+b(3)-1);
  if max(blk(:)) - min(blk(:)) <= T || b(3) == 1
    leaves(end+1, :) = b; %#ok<AGROW>
  else
    h = b(3) / 2;
    stack = [stack; b(1) b(2) h; b(1) b(2)+h h; b(1)+h b(2) h; b(1)+h b(2)+h h]; %#ok<AGROW>
  end
end
fprintf('Split phase: %d homogeneous leaf blocks (sizes: %s)\n', size(leaves, 1), ...
        mat2str(arrayfun(@(s) nnz(leaves(:, 3) == s), [16 8 4 2 1])));

% Merge: union-find on adjacent leaves whose combined range <= T
lab = zeros(n); for k = 1:size(leaves, 1)
  b = leaves(k, :); lab(b(1):b(1)+b(3)-1, b(2):b(2)+b(3)-1) = k;
end
parent = 1:size(leaves, 1);
lo = arrayfun(@(k) min(f(lab == k)), 1:size(leaves, 1));
hi = arrayfun(@(k) max(f(lab == k)), 1:size(leaves, 1));
changed = true;
while changed
  changed = false;
  for i = 1:n
    for j = 1:n
      for d = [0 1; 1 0]'
        i2 = i + d(1); j2 = j + d(2);
        if i2 > n || j2 > n, continue; end
        a = lab(i, j); b = lab(i2, j2);
        while parent(a) ~= a, a = parent(a); end
        while parent(b) ~= b, b = parent(b); end
        if a ~= b && max(hi(a), hi(b)) - min(lo(a), lo(b)) <= T
          parent(b) = a; lo(a) = min(lo(a), lo(b)); hi(a) = max(hi(a), hi(b)); changed = true;
        end
      end
    end
  end
end
root = zeros(n);
for k = 1:numel(lab), r = lab(k); while parent(r) ~= r, r = parent(r); end, root(k) = r; end
[~, ~, final] = unique(root);
final = reshape(final, n, n);
fprintf('Merge phase: %d regions\n', max(final(:)));
sym = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
for r = 1:n, fprintf('%s\n', sym(final(r, :))); end
