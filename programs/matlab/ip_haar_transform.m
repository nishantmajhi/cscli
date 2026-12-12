% Course: CSC332 Image Processing
% Unit 3: Other image transforms - Haar transform
% Builds the orthonormal N x N Haar matrix from h_k(z), applies T = H f H',
% and shows one-level Haar wavelet decomposition into LL, LH, HL, HH bands.
% Run: octave --no-gui --quiet ip_haar_transform.m   (or run in MATLAB)

N = 8; n = log2(N);
Hr = zeros(N);
z = (0:N-1) / N;
Hr(1, :) = 1 / sqrt(N);
for k = 1:N-1
  p = floor(log2(k)); q = k - 2^p + 1;      % k = 2^p + q - 1
  lo = (q - 1) / 2^p; mid = (q - 0.5) / 2^p; hi = q / 2^p;
  Hr(k+1, z >= lo & z < mid) =  2^(p/2) / sqrt(N);
  Hr(k+1, z >= mid & z < hi) = -2^(p/2) / sqrt(N);
end
disp('Haar matrix H8 (x sqrt(8)):'); disp(round(Hr * sqrt(N) * 1000) / 1000);
fprintf('Orthonormal (H*H'' = I): %d\n', max(max(abs(Hr * Hr' - eye(N)))) < 1e-12);

f = [52 55 61 66 70 61 64 73;
     63 59 55 90 109 85 69 72;
     62 59 68 113 144 104 66 73;
     63 58 71 122 154 106 70 69;
     67 61 68 104 126 88 68 70;
     79 65 60 70 77 68 58 75;
     85 71 64 59 55 61 65 83;
     87 79 69 68 65 76 78 94];
T = Hr * f * Hr';
disp('Haar coefficients (rounded):'); disp(round(T));
fprintf('Reconstruction error: %.2e\n', max(max(abs(Hr' * T * Hr - f))));

% One level of the Haar wavelet: average and difference of pixel pairs
a = (f(:, 1:2:end) + f(:, 2:2:end)) / 2;  d = (f(:, 1:2:end) - f(:, 2:2:end)) / 2;
LL = (a(1:2:end, :) + a(2:2:end, :)) / 2; LH = (a(1:2:end, :) - a(2:2:end, :)) / 2;
HL = (d(1:2:end, :) + d(2:2:end, :)) / 2; HH = (d(1:2:end, :) - d(2:2:end, :)) / 2;
disp('LL band (half-size approximation):'); disp(LL);
fprintf('Mean |detail| in LH %.2f, HL %.2f, HH %.2f (small -> compressible)\n', ...
        mean(abs(LH(:))), mean(abs(HL(:))), mean(abs(HH(:))));
