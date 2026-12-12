% Course: CSC332 Image Processing
% Unit 1/6: Connected component labelling (two-pass algorithm)
% Pass 1 assigns provisional labels from the already-visited neighbours and
% records label equivalences (union-find); pass 2 replaces each label by its
% root. Compares 4- and 8-connectivity and prints area and centroid.
% Run: octave --no-gui --quiet ip_connected_components.m   (or run in MATLAB)

B = [0 1 1 0 0 0 0 1 1 1 0 0 0 0;
     0 1 1 0 0 0 0 0 0 1 0 0 1 1;
     0 0 0 1 0 0 1 1 0 1 0 0 1 1;
     0 0 0 1 1 0 1 0 0 0 0 0 0 0;
     1 1 0 0 0 0 1 1 1 0 0 1 0 0;
     1 0 0 0 1 0 0 0 0 0 1 1 1 0;
     1 1 1 0 1 0 0 0 0 0 0 1 0 0];
[M, N] = size(B);
for conn = [4 8]
  if conn == 4, nb = [-1 0; 0 -1]; else, nb = [-1 -1; -1 0; -1 1; 0 -1]; end
  L = zeros(M, N); parent = []; next = 0;
  for i = 1:M                                    % pass 1
    for j = 1:N
      if ~B(i, j), continue; end
      labs = [];
      for k = 1:size(nb, 1)
        r = i + nb(k, 1); c = j + nb(k, 2);
        if r >= 1 && c >= 1 && c <= N && L(r, c) > 0, labs(end+1) = L(r, c); end %#ok<AGROW>
      end
      if isempty(labs)
        next = next + 1; parent(next) = next; L(i, j) = next; %#ok<AGROW>
      else
        m = min(labs); L(i, j) = m;
        for l = labs                               % union the equivalent labels
          a = l; while parent(a) ~= a, a = parent(a); end
          b = m; while parent(b) ~= b, b = parent(b); end
          parent(max(a, b)) = min(a, b);
        end
      end
    end
  end
  for k = find(L)'                                 % pass 2
    r = L(k); while parent(r) ~= r, r = parent(r); end, L(k) = r;
  end
  [~, ~, L(B > 0)] = unique(L(B > 0));            % renumber 1..K
  K = max(L(:));
  fprintf('\n%d-connectivity: %d provisional labels -> %d components\n', conn, next, K);
  disp(L);
  for k = 1:K
    [r, c] = find(L == k);
    fprintf('  component %d: area %2d, centroid (%.2f, %.2f)\n', k, numel(r), mean(r), mean(c));
  end
end
