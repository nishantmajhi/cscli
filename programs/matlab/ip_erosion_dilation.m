% Course: CSC332 Image Processing
% Unit 5: Dilation and erosion of binary images
% Dilation A (+) B = {z : (B^)_z intersects A}; erosion A (-) B = {z : (B)_z
% fits in A}. Implemented by sliding a 3x3 (or cross) structuring element;
% shows growth/shrinking, gap bridging and the duality (A (-) B)^c = A^c (+) B^.
% Run: octave --no-gui --quiet ip_erosion_dilation.m   (or run in MATLAB)

show = @(B) disp(char('.' + B * ('#' - '.')));
A = false(11, 26);
A(3:9, 3:10) = true;            % square
A(4:8, 13:22) = true;           % rectangle, 2-pixel gap from the square
A(6, 17:19) = false;            % small hole
A(2, 24) = true;                % isolated noise pixel
disp('A:'); show(A);

for se = {true(3), logical([0 1 0; 1 1 1; 0 1 0])}
  B = se{1}; [M, N] = size(A);
  Ap = false(M + 2, N + 2); Ap(2:end-1, 2:end-1) = A;     % zero padding
  D = false(M, N); E = false(M, N);
  for x = 1:M
    for y = 1:N
      w = Ap(x:x+2, y:y+2);
      D(x, y) = any(w(B));      % hit: any overlap (B symmetric so B^ = B)
      E(x, y) = all(w(B));      % fit: B completely inside A
    end
  end
  fprintf('\nStructuring element:\n'); disp(double(B));
  fprintf('Dilation (%d -> %d pixels): fills the hole, bridges the gap\n', nnz(A), nnz(D)); show(D);
  fprintf('Erosion (%d -> %d pixels): removes the noise pixel, shrinks objects\n', nnz(A), nnz(E)); show(E);
  % Duality check using complement (pad with true so the border behaves)
  Ac = ~A; Acp = true(M + 2, N + 2); Acp(2:end-1, 2:end-1) = Ac; Dc = false(M, N);
  for x = 1:M, for y = 1:N, w = Acp(x:x+2, y:y+2); Dc(x, y) = any(w(B)); end, end
  fprintf('Duality (A erode B)^c == A^c dilate B: %d\n', isequal(~E, Dc));
end
