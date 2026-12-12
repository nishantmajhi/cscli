% Course: CSC332 Image Processing
% Unit 7: Boundary descriptors - Freeman chain code and shape number
% Traces the outer boundary of a binary object (8-connected boundary following),
% writes the 8-direction chain code, makes it start-point invariant (minimum
% circular rotation) and rotation invariant (first difference), and takes the
% shape number of a 4-directional code on a coarse grid.
% Run: octave --no-gui --quiet ip_chain_code_shape_number.m   (or run in MATLAB)

B = false(9, 12);
B(2:7, 3:9) = true; B(2:3, 8:9) = false; B(6:7, 3) = false;   % irregular blob
disp(char('.' + B * ('#' - '.')));

% 8-direction codes: 0 = east, then counter-clockwise (rows grow downwards)
dirs = [0 1; -1 1; -1 0; -1 -1; 0 -1; 1 -1; 1 0; 1 1];
[c0, r0] = ind2sub(size(B'), find(B', 1));   % topmost, then leftmost object pixel
start = [r0 c0]; cur = start; code = []; dir = 7;
while true
  % search neighbours counter-clockwise, starting just after where we came from
  if mod(dir, 2) == 0, d0 = mod(dir + 7, 8); else, d0 = mod(dir + 6, 8); end
  for k = 0:7
    d = mod(d0 + k, 8); nb = cur + dirs(d + 1, :);
    if all(nb >= 1) && nb(1) <= size(B, 1) && nb(2) <= size(B, 2) && B(nb(1), nb(2))
      break;
    end
  end
  code(end+1) = d; cur = nb; dir = d; %#ok<AGROW>
  if isequal(cur, start), break; end
end
fprintf('Start pixel (%d,%d), boundary length %d\n', start, numel(code));
fprintf('8-direction chain code: %s\n', sprintf('%d', code));

% Normalize for starting point: smallest integer among all rotations
best = code;
for s = 1:numel(code) - 1
  cand = circshift(code, [0 -s]);
  dif = find(cand ~= best, 1);
  if ~isempty(dif) && cand(dif) < best(dif), best = cand; end
end
fprintf('Start-point normalized:  %s\n', sprintf('%d', best));
fd = mod(code - circshift(code, [0 1]), 8);   % first difference (counter-clockwise)
fprintf('First difference (rotation invariant): %s\n', sprintf('%d', fd));

% Shape number of a 4-direction chain code (example: 2x4 rectangle, order 12)
c4 = [0 0 0 0 3 3 2 2 2 2 1 1];
d4 = mod(c4 - circshift(c4, [0 1]), 4);
sn = d4;
for s = 1:numel(d4) - 1
  cand = circshift(d4, [0 -s]); dif = find(cand ~= sn, 1);
  if ~isempty(dif) && cand(dif) < sn(dif), sn = cand; end
end
fprintf('\n4-direction code of a 2x4 rectangle: %s\n', sprintf('%d', c4));
fprintf('Difference: %s, shape number (order %d): %s\n', sprintf('%d', d4), numel(sn), sprintf('%d', sn));
