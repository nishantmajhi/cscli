% Course: CSC332 Image Processing
% Unit 1: Basic relationships between pixels - neighbours, adjacency,
% connectivity and distance measures (Euclidean, city-block D4, chessboard D8)
% Run: octave --no-gui --quiet ip_pixel_neighbors_distance.m   (or run in MATLAB)

p = [3 3];                                   % pixel of interest (row, col)
N4 = [p + [-1 0]; p + [1 0]; p + [0 -1]; p + [0 1]];
ND = [p + [-1 -1]; p + [-1 1]; p + [1 -1]; p + [1 1]];
N8 = [N4; ND];
fprintf('N4(p) of p = (%d,%d):', p); fprintf(' (%d,%d)', N4'); fprintf('\n');
fprintf('ND(p):'); fprintf(' (%d,%d)', ND'); fprintf('\n');
fprintf('N8(p) = N4 u ND has %d pixels\n\n', size(N8, 1));

q = [6 7];
De = sqrt(sum((p - q).^2));
D4 = sum(abs(p - q));
D8 = max(abs(p - q));
fprintf('Distances between p = (%d,%d) and q = (%d,%d):\n', p, q);
fprintf('  Euclidean De = %.4f\n  City-block D4 = %d\n  Chessboard D8 = %d\n\n', De, D4, D8);

% Distance maps from the centre of a 7x7 grid
[C, R] = meshgrid(1:7, 1:7);
disp('D4 distance from centre (diamond shapes):'); disp(abs(R - 4) + abs(C - 4));
disp('D8 distance from centre (square shapes):'); disp(max(abs(R - 4), abs(C - 4)));

% 4-connectivity vs 8-connectivity: are pixels A and B connected?
B = [1 0 0 0;
     0 1 0 0;
     0 0 1 1;
     0 0 0 1];
disp('Binary image V = {1}:'); disp(B);
for conn = [4 8]
  if conn == 4, offs = [-1 0; 1 0; 0 -1; 0 1];
  else, offs = [-1 0; 1 0; 0 -1; 0 1; -1 -1; -1 1; 1 -1; 1 1]; end
  % breadth-first search from (1,1)
  seen = false(size(B)); queue = [1 1]; seen(1, 1) = true;
  while ~isempty(queue)
    cur = queue(1, :); queue(1, :) = [];
    for k = 1:size(offs, 1)
      nb = cur + offs(k, :);
      if all(nb >= 1) && all(nb <= size(B)) && B(nb(1), nb(2)) && ~seen(nb(1), nb(2))
        seen(nb(1), nb(2)) = true; queue(end + 1, :) = nb; %#ok<AGROW>
      end
    end
  end
  fprintf('%d-connected path from (1,1) to (4,4)? %d  (%d pixels reachable)\n', ...
          conn, seen(4, 4), nnz(seen));
end
disp('Diagonal steps need 8-adjacency (or m-adjacency) to connect.');
