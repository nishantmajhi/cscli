% Course: CSC332 Image Processing
% Unit 6: Edge linking and boundary detection - local processing
% Two edge pixels in a 3x3 neighbourhood are linked when their gradient
% magnitudes differ by <= E and their angles by <= A. Linked pixels are
% grouped into chains (edge segments) by a flood fill over the links.
% Run: octave --no-gui --quiet ip_edge_linking.m   (or run in MATLAB)

randn('seed', 3);
[X, Y] = meshgrid(1:32, 1:14);
f = 40 + 160 * (Y >= 8) + 80 * (X >= 22 & Y < 8);       % horizontal and vertical edge
f(8:end, 10:12) = 40;                                    % break in the horizontal edge
f = f + 4 * randn(size(f));
gx = conv2(f, [1 0 -1; 2 0 -2; 1 0 -1], 'same');
gy = conv2(f, [1 2 1; 0 0 0; -1 -2 -1], 'same');
Mg = hypot(gx, gy); Mg([1 end], :) = 0; Mg(:, [1 end]) = 0;
ang = atan2d(gy, gx);
edge = Mg > 0.3 * max(Mg(:));
fprintf('Edge pixels: %d\n', nnz(edge));

Emax = 0.25 * max(Mg(:)); Amax = 30;
label = zeros(size(Mg)); nlab = 0;
for i = 1:numel(Mg)
  if ~edge(i) || label(i), continue; end
  nlab = nlab + 1; stack = i; label(i) = nlab;
  while ~isempty(stack)
    p = stack(end); stack(end) = [];
    [r, c] = ind2sub(size(Mg), p);
    for dr = -1:1
      for dc = -1:1
        rr = r + dr; cc = c + dc;
        if rr < 1 || cc < 1 || rr > size(Mg, 1) || cc > size(Mg, 2), continue; end
        q = sub2ind(size(Mg), rr, cc);
        da = abs(mod(ang(p) - ang(q) + 180, 360) - 180);
        if edge(q) && ~label(q) && abs(Mg(p) - Mg(q)) <= Emax && da <= Amax
          label(q) = nlab; stack(end+1) = q; %#ok<AGROW>
        end
      end
    end
  end
end
fprintf('Linked into %d segments (E = %.0f, A = %d degrees)\n', nlab, Emax, Amax);
sym = ['.' char('A' + (0:25))];
for r = 1:size(label, 1)
  fprintf('%s\n', sym(min(label(r, :), 26) + 1));      % '.' = not an edge
end
for k = 1:nlab
  [r, c] = find(label == k);
  fprintf('Segment %c: %3d pixels, mean angle %6.1f deg, rows %d-%d, cols %d-%d\n', ...
          sym(k + 1), numel(r), mean(ang(label == k)), min(r), max(r), min(c), max(c));
end
