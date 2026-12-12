% Course: CSC332 Image Processing
% Unit 3: Fast Fourier Transform
% Iterative radix-2 decimation-in-time FFT (bit reversal + butterflies) written
% by hand, applied to rows then columns to get the 2D FFT; compared with the
% O(N^2) DFT in operation count and with fft2 in value.
% Run: octave --no-gui --quiet ip_fft_2d.m   (or run in MATLAB)

N = 8;
x = [1 2 3 4 4 3 2 1];
% --- 1-D radix-2 FFT, written inline so the script runs in Octave and MATLAB
bits = log2(N);
rev = zeros(1, N);
for k = 0:N-1                                   % bit-reversed index
  b = dec2bin(k, bits); rev(k+1) = bin2dec(fliplr(b));
end
X = x(rev + 1);
fprintf('Bit-reversed order: %s\n', mat2str(rev));
len = 2;
while len <= N
  W = exp(-2j * pi * (0:len/2-1) / len);       % twiddle factors
  for s = 1:len:N
    a = X(s:s+len/2-1); b = X(s+len/2:s+len-1) .* W;
    X(s:s+len/2-1) = a + b;                     % butterfly
    X(s+len/2:s+len-1) = a - b;
  end
  len = 2 * len;
end
fprintf('Hand FFT:  %s\n', mat2str(round(X * 1000) / 1000));
fprintf('fft():     %s\n', mat2str(round(fft(x) * 1000) / 1000));

% --- 2-D FFT = 1-D FFT of every row, then of every column
M = 8; rand('seed', 1); f = round(255 * rand(M));
Wm = exp(-2j * pi * (0:M-1)' * (0:M-1) / M);   % used only for checking
F = f;
for pass = 1:2
  for r = 1:M
    row = F(r, :);
    Xr = row(rev + 1); len = 2;
    while len <= M
      W = exp(-2j * pi * (0:len/2-1) / len);
      for s = 1:len:M
        a = Xr(s:s+len/2-1); b = Xr(s+len/2:s+len-1) .* W;
        Xr(s:s+len/2-1) = a + b; Xr(s+len/2:s+len-1) = a - b;
      end
      len = 2 * len;
    end
    F(r, :) = Xr;
  end
  F = F.';                                      % second pass works on columns
end
fprintf('\n2-D hand FFT vs fft2 max error: %.2e\n', max(abs(F(:) - reshape(fft2(f), [], 1))));
fprintf('2-D hand FFT vs DFT matrices:   %.2e\n', max(max(abs(F - Wm * f * Wm.'))));

fprintf('\nComplex multiplications, 1-D length N:\n   N     DFT N^2   FFT (N/2)log2 N   speed-up\n');
for n = 2.^(3:2:11)
  fprintf('%5d %10d %14d %12.1f\n', n, n^2, n / 2 * log2(n), n^2 / (n / 2 * log2(n)));
end
