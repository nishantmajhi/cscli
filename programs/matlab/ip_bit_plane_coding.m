% Course: CSC332 Image Processing
% Unit 4: Image compression - bit-plane coding with Gray code
% Splits an 8-bit image into binary planes and run-length codes each plane;
% converting to Gray code (g = a XOR (a >> 1)) first reduces the number of
% transitions, so the planes compress better.
% Run: octave --no-gui --quiet ip_bit_plane_coding.m   (or run in MATLAB)

[X, Y] = meshgrid(1:64, 1:32);
f = uint8(round(100 + 40 * sin(X / 10) + 20 * cos(Y / 7)));   % smooth image near 127/128
gray = bitxor(f, bitshift(f, -1));                             % binary -> Gray code
fprintf('Example: 127 = %s binary, %s Gray;  128 = %s binary, %s Gray\n', ...
        dec2bin(127, 8), dec2bin(bitxor(127, bitshift(127, -1)), 8), ...
        dec2bin(128, 8), dec2bin(bitxor(128, bitshift(128, -1)), 8));

fprintf('\nplane   runs(binary)  runs(Gray)\n');
tb = 0; tg = 0;
for k = 8:-1:1
  pb = bitget(f, k); pg = bitget(gray, k);
  % number of runs = rows + number of value changes along each row
  rb = size(f, 1) + nnz(diff(double(pb), 1, 2));
  rg = size(f, 1) + nnz(diff(double(pg), 1, 2));
  tb = tb + rb; tg = tg + rg;
  fprintf('%4d %12d %11d\n', k - 1, rb, rg);
end
fprintf('total %11d %11d\n', tb, tg);
fprintf('Raw size: %d bits. RLE (7 bits/run) binary %.2f:1, Gray %.2f:1\n', ...
        numel(f) * 8, numel(f) * 8 / (7 * tb), numel(f) * 8 / (7 * tg));

% Gray -> binary decoding: a_7 = g_7, a_i = g_i XOR a_{i+1}
a = gray; s = bitshift(gray, -1);
while any(s(:))
  a = bitxor(a, s); s = bitshift(s, -1);
end
fprintf('Gray-code decoding recovers the image: %d\n', isequal(a, f));
disp('The noisy low-order planes have many short runs, so RLE expands them;');
disp('in practice only the high-order planes are run-length coded.');
