% Course: CSC332 Image Processing
% Unit 3: Filtering in the frequency domain - the convolution theorem
% f * h  <->  F . H. Shows that circular convolution in space equals a product
% of DFTs, and that zero padding to P >= M + m - 1 avoids wrap-around error.
% Run: octave --no-gui --quiet ip_convolution_theorem.m   (or run in MATLAB)

rand('seed', 9);
f = round(10 * rand(6));                    % 6 x 6 image
h = [1 2 1; 2 4 2; 1 2 1] / 16;             % 3 x 3 smoothing kernel
[M, N] = size(f); [m, n] = size(h);

% Linear convolution in space (full size M+m-1 x N+n-1)
g_lin = zeros(M + m - 1, N + n - 1);
for x = 1:M
  for y = 1:N
    g_lin(x:x+m-1, y:y+n-1) = g_lin(x:x+m-1, y:y+n-1) + f(x, y) * h;
  end
end
fprintf('Hand linear convolution equals conv2: %d\n', max(max(abs(g_lin - conv2(f, h)))) < 1e-12);

% Without padding: product of 6x6 DFTs = circular convolution (wrap-around)
H6 = zeros(M, N); H6(1:m, 1:n) = h;
g_circ = real(ifft2(fft2(f) .* fft2(H6)));
fprintf('Unpadded DFT product vs linear result (top-left 6x6): max error %.3f\n', ...
        max(max(abs(g_circ - g_lin(1:M, 1:N)))));

% With padding to P x Q = (M+m-1) x (N+n-1)
P = M + m - 1; Q = N + n - 1;
fp = zeros(P, Q); fp(1:M, 1:N) = f;
hp = zeros(P, Q); hp(1:m, 1:n) = h;
g_pad = real(ifft2(fft2(fp) .* fft2(hp)));
fprintf('Padded to %dx%d: max error %.2e (theorem holds)\n', P, Q, max(abs(g_pad(:) - g_lin(:))));

fprintf('\nCost for a 512x512 image and 31x31 kernel:\n');
fprintf('  spatial: %d multiplications\n', 512^2 * 31^2);
Pn = 1024;
fprintf('  FFT (3 2-D FFTs of %dx%d + product): about %d\n', Pn, Pn, round(3 * 2 * Pn^2 * log2(Pn) + Pn^2));
