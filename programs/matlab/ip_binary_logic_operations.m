% Course: CSC332 Image Processing
% Unit 5: Logic operations involving binary images
% AND, OR, NOT, XOR and A AND (NOT B) of two binary shapes, plus using a
% binary mask (AND) to extract a region of interest from a grey image.
% Run: octave --no-gui --quiet ip_binary_logic_operations.m   (or run in MATLAB)

show = @(B) disp(char('.' + B * ('#' - '.')));
[X, Y] = meshgrid(1:24, 1:10);
A = (X - 9).^2 + (Y - 5.5).^2 <= 16;          % disc
B = abs(X - 15) <= 5 & abs(Y - 5.5) <= 3;     % rectangle
ops = {A, B, ~A, A & B, A | B, xor(A, B), A & ~B};
names = {'A (disc)', 'B (rectangle)', 'NOT A', 'A AND B', 'A OR B', 'A XOR B', 'A AND (NOT B)'};
for k = 1:numel(ops)
  fprintf('%s: %d pixels\n', names{k}, nnz(ops{k})); show(ops{k});
end
fprintf('Check |A OR B| = |A| + |B| - |A AND B|: %d\n', nnz(A | B) == nnz(A) + nnz(B) - nnz(A & B));

% Masking a grey image: keep pixels inside A, zero elsewhere
g = uint8(10 * X);
roi = g .* uint8(A);
fprintf('ROI masking keeps %d pixels, mean grey inside ROI %.1f\n', nnz(roi), mean(double(g(A))));
