% Course: CSC332 Image Processing
% Unit 3: Other image transforms - Walsh-Hadamard transform
% Builds H_N recursively (H_2N = [H_N H_N; H_N -H_N]), orders rows by
% sequency (number of sign changes), computes T = H f H / N and its inverse,
% and shows energy compaction for a smooth block.
% Run: octave --no-gui --quiet ip_hadamard_transform.m   (or run in MATLAB)

N = 8;
H = 1;
while size(H, 1) < N
  H = [H H; H -H];                     % Sylvester construction
end
disp('Natural-order Hadamard matrix H8:'); disp(H);
seq = sum(abs(diff(H, 1, 2)) > 0, 2);  % sign changes per row
fprintf('Sequency of each row: %s\n', mat2str(seq'));
[~, ord] = sort(seq);
W = H(ord, :);                         % sequency-ordered (Walsh) matrix
fprintf('H*H'' = N*I: %d\n', isequal(H * H', N * eye(N)));

% 2-D transform of an 8x8 block: T = W f W' / N, inverse f = W' T W / N
[X, Y] = meshgrid(0:7);
f = round(100 + 10 * X + 5 * Y);       % smooth ramp
T = W * f * W' / N;
disp('Smooth 8x8 block:'); disp(f);
disp('Walsh-Hadamard coefficients (sequency order):'); disp(round(T * 100) / 100);
fr = W' * T * W / N;
fprintf('Inverse reconstruction error: %.2e\n', max(abs(fr(:) - f(:))));
E = sort(T(:).^2, 'descend');
fprintf('Energy in the 4 largest of 64 coefficients: %.2f%%\n', 100 * sum(E(1:4)) / sum(E));
fprintf('Only additions/subtractions are needed (entries are +1/-1).\n');
