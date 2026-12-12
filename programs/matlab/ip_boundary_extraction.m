% Course: CSC332 Image Processing
% Unit 5: Morphological algorithms - boundary extraction, hole filling, hit-or-miss
% Boundary beta(A) = A - (A (-) B); region (hole) filling by iterating
% X_k = (X_{k-1} (+) B) AND A^c from a seed; hit-or-miss transform to find
% a 3x3 square pattern.
% Run: octave --no-gui --quiet ip_boundary_extraction.m   (or run in MATLAB)

show = @(B) disp(char('.' + B * ('#' - '.')));
[X, Y] = meshgrid(1:30, 1:14);
A = ((X - 10).^2 / 64 + (Y - 7.5).^2 / 30 <= 1) | (abs(X - 24) <= 4 & abs(Y - 7) <= 4);
disp('A:'); show(A);

erode = @(I, B) conv2(double(I), double(B), 'same') == nnz(B);
dilate = @(I, B) conv2(double(I), double(B), 'same') > 0;
beta = A & ~erode(A, ones(3));
fprintf('Boundary A - (A erode B), %d pixels (8-connected, 1 pixel thick):\n', nnz(beta)); show(beta);

% Hole filling inside the elliptical boundary
Bd = beta & X < 19;                                   % boundary of the ellipse only
cross = [0 1 0; 1 1 1; 0 1 0];
Xk = false(size(A)); Xk(7, 10) = true;                % seed inside
k = 0;
while true
  Xn = dilate(Xk, cross) & ~Bd; k = k + 1;
  if isequal(Xn, Xk), break; end
  Xk = Xn;
end
fprintf('Hole filling from seed (7,10) converged after %d iterations, %d pixels:\n', k, nnz(Xk | Bd));
show(Xk | Bd);

% Hit-or-miss: find 3x3 isolated squares in a test image
I = false(9, 20); I(2:4, 2:4) = true; I(5:7, 9:11) = true; I(2:5, 15:18) = true;
B1 = true(3);                                         % object part (must hit)
B2 = true(5); B2(2:4, 2:4) = false;                   % background ring (must miss)
hm = erode(I, B1) & erode(~I, B2);
[r, c] = find(hm);
fprintf('Hit-or-miss for an isolated 3x3 square: found at centres %s\n', mat2str([r c]));
disp('(the 4x4 block does not match because its ring is not background)');
