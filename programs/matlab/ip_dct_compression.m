% Course: CSC332 Image Processing
% Unit 3/4: Transform coding - JPEG-style DCT compression of 8x8 blocks
% Level shift, 8x8 DCT, quantization with the JPEG luminance table (scaled by
% a quality factor), zig-zag scan; then dequantize and inverse DCT. Reports
% non-zero coefficients, an estimate of bits, compression ratio and PSNR.
% Run: octave --no-gui --quiet ip_dct_compression.m   (or run in MATLAB)

N = 8; C = zeros(N);
for u = 0:N-1
  C(u+1, :) = sqrt((2 - (u == 0)) / N) * cos((2 * (0:N-1) + 1) * u * pi / (2 * N));
end
Q50 = [16 11 10 16 24 40 51 61; 12 12 14 19 26 58 60 55; 14 13 16 24 40 57 69 56;
       14 17 22 29 51 87 80 62; 18 22 37 56 68 109 103 77; 24 35 55 64 81 104 113 92;
       49 64 78 87 103 121 120 101; 72 92 95 98 112 100 103 99];
% zig-zag order of an 8x8 block
[cc, rr] = meshgrid(1:8); s = rr + cc;
key = s * 100 + (mod(s, 2) == 0) .* (-rr) + (mod(s, 2) == 1) .* rr;
[~, zz] = sort(key(:));

[X, Y] = meshgrid(1:32, 1:32);
f = round(128 + 60 * sin(X / 6) .* cos(Y / 9) + 50 * ((X - 20).^2 + (Y - 14).^2 < 40));
f = min(max(f, 0), 255);

for quality = [90 50 10]
  if quality < 50, sc = 5000 / quality; else, sc = 200 - 2 * quality; end
  Q = max(floor((Q50 * sc + 50) / 100), 1);
  rec = zeros(size(f)); nz = 0;
  for i = 1:8:32
    for j = 1:8:32
      blk = f(i:i+7, j:j+7) - 128;
      T = C * blk * C';                    % forward DCT
      q = round(T ./ Q);                   % quantization (the lossy step)
      zq = q(zz);                          % zig-zag sequence
      last = find(zq, 1, 'last'); if isempty(last), last = 0; end
      nz = nz + nnz(q);
      rec(i:i+7, j:j+7) = C' * (q .* Q) * C + 128;
    end
  end
  rec = min(max(round(rec), 0), 255);
  mse = mean((rec(:) - f(:)).^2);
  bits = nz * 8 + 16 * 4;                  % rough: 8 bits per non-zero + EOBs
  fprintf('Quality %2d: non-zero coeffs %4d of %d, ~%5d bits, ratio %.1f:1, PSNR %.2f dB\n', ...
          quality, nz, numel(f), bits, numel(f) * 8 / bits, 10 * log10(255^2 / mse));
end
fprintf('Zig-zag order of first 10 positions (linear index): %s\n', mat2str(zz(1:10)'));
