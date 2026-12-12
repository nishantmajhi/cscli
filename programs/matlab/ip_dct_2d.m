% Course: CSC332 Image Processing
% Unit 3: Other image transforms - Discrete Cosine Transform (DCT-II)
% C(u,v) = a(u) a(v) sum sum f(x,y) cos((2x+1)u pi/2N) cos((2y+1)v pi/2N),
% built as an orthonormal matrix C so that T = C f C'. Shows energy compaction
% and reconstruction from only the low-frequency coefficients.
% Run: octave --no-gui --quiet ip_dct_2d.m   (or run in MATLAB)

N = 8;
C = zeros(N);
for u = 0:N-1
  a = sqrt(2 / N); if u == 0, a = sqrt(1 / N); end
  C(u+1, :) = a * cos((2 * (0:N-1) + 1) * u * pi / (2 * N));
end
fprintf('DCT matrix is orthonormal: %d\n', max(max(abs(C * C' - eye(N)))) < 1e-12);

f = [52 55 61 66 70 61 64 73;
     63 59 55 90 109 85 69 72;
     62 59 68 113 144 104 66 73;
     63 58 71 122 154 106 70 69;
     67 61 68 104 126 88 68 70;
     79 65 60 70 77 68 58 75;
     85 71 64 59 55 61 65 83;
     87 79 69 68 65 76 78 94];
fs = f - 128;                              % level shift as in JPEG
T = C * fs * C';
disp('8x8 DCT coefficients of the level-shifted block (rounded):'); disp(round(T));
fprintf('DC coefficient = 8 x mean = %.2f\n', 8 * mean(fs(:)));

% Direct formula check for one coefficient
u = 1; v = 2; s = 0;
for x = 0:7
  for y = 0:7
    s = s + fs(x+1, y+1) * cos((2*x+1)*u*pi/16) * cos((2*y+1)*v*pi/16);
  end
end
fprintf('Direct formula C(1,2) = %.4f, matrix = %.4f\n', sqrt(2/8) * sqrt(2/8) * s, T(2, 3));

E = T.^2;
[Vv, Uu] = meshgrid(0:7);
for K = [1 3 6 10]
  keep = (Uu + Vv) < K;                    % low-frequency triangle (zig-zag order)
  fr = C' * (T .* keep) * C + 128;
  fprintf('Keep %2d coefficients (u+v < %2d): energy %.2f%%, RMSE %.2f\n', ...
          nnz(keep), K, 100 * sum(E(keep)) / sum(E(:)), sqrt(mean((fr(:) - f(:)).^2)));
end
