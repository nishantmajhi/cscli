% Course: CSC332 Image Processing
% Unit 7: Boundary descriptors - Fourier descriptors
% Boundary points as complex numbers s(k) = x(k) + j y(k); a(u) = DFT of s.
% Reconstruction from the first P descriptors approximates the shape;
% |a(u)| / |a(1)| (with a(0) dropped) is invariant to translation, rotation,
% scale and starting point.
% Run: octave --no-gui --quiet ip_fourier_descriptors.m   (or run in MATLAB)

% Boundary of a 5-pointed star, K = 64 points
K = 64; t = 2 * pi * (0:K-1) / K;
rad = 10 + 4 * cos(5 * t);
s = rad .* cos(t) + 1j * rad .* sin(t);
a = fft(s);
fprintf('a(0)/K = centroid = (%.2f, %.2f)\n', real(a(1)) / K, imag(a(1)) / K);
[~, ord] = sort(abs(a), 'descend');
fprintf('Largest descriptors at frequency indices: %s\n', mat2str(ord(1:5) - 1));

for P = [3 9 13 63]
  keep = zeros(1, K);                         % keep frequencies -(P-1)/2 .. (P-1)/2
  idx = [1:(P + 1) / 2, K - (P - 1) / 2 + 1:K];
  keep(idx) = a(idx);
  sr = ifft(keep);
  fprintf('Reconstruct with %2d descriptors: max error %.3f\n', P, max(abs(sr - s)));
end

% Invariance: translate, rotate by 30 deg, scale by 2, change starting point
s2 = circshift(2 * exp(1j * pi / 6) * s + (5 + 3j), [0 7]);
a2 = fft(s2);
inv1 = abs(a(2:end)) / abs(a(2)); inv2 = abs(a2(2:end)) / abs(a2(2));
fprintf('Normalized descriptors equal after translation/rotation/scale/shift: %d\n', ...
        max(abs(inv1 - inv2)) < 1e-9);

% Compare with a circle and a square: distance between descriptor vectors
c = 10 * exp(1j * t);
sq = zeros(1, K);
for k = 1:K, sq(k) = 10 * exp(1j * t(k)) / max(abs(cos(t(k))), abs(sin(t(k)))); end
A = abs([fft(s); fft(s2); fft(c); fft(sq)]);    % one shape per row
A = A(:, 2:16) ./ repmat(A(:, 2), 1, 15);       % drop a(0), divide by |a(1)|
fprintf('Descriptor distance star-star(transformed) %.3f, star-circle %.3f, star-square %.3f\n', ...
        norm(A(1, :) - A(2, :)), norm(A(1, :) - A(3, :)), norm(A(1, :) - A(4, :)));
