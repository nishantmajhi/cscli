% Course: CSC332 Image Processing
% Unit 3: Computing and visualizing the 2D DFT
% F(u,v) = sum_x sum_y f(x,y) e^{-j2pi(ux/M + vy/N)} computed directly and as a
% separable matrix product, checked against fft2; centring with (-1)^(x+y),
% DC term = sum of pixels, log-magnitude spectrum and the inverse DFT.
% Run: octave --no-gui --quiet ip_dft_2d.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / max(double(I(:)))));

M = 16; N = 16;
f = zeros(M, N); f(6:11, 7:10) = 1;               % white rectangle 6 x 4

% (1) Direct quadruple sum (slow, O(M^2 N^2))
F1 = zeros(M, N);
for u = 0:M-1
  for v = 0:N-1
    s = 0;
    for x = 0:M-1
      for y = 0:N-1
        s = s + f(x+1, y+1) * exp(-1j * 2 * pi * (u * x / M + v * y / N));
      end
    end
    F1(u+1, v+1) = s;
  end
end
% (2) Separable: 1-D DFT of rows then columns, F = WM * f * WN
WM = exp(-1j * 2 * pi * (0:M-1)' * (0:M-1) / M);
WN = exp(-1j * 2 * pi * (0:N-1)' * (0:N-1) / N);
F2 = WM * f * WN;
fprintf('Direct vs separable max error: %.2e\n', max(abs(F1(:) - F2(:))));
fprintf('Direct vs fft2 max error:      %.2e\n', max(abs(F1(:) - reshape(fft2(f), [], 1))));
fprintf('DC term F(0,0) = %.1f = sum of pixels %d\n', real(F1(1, 1)), sum(f(:)));

% Centring: multiplying by (-1)^(x+y) moves F(0,0) to (M/2, N/2)
[Y, X] = meshgrid(0:N-1, 0:M-1);
Fc = fft2(f .* (-1).^(X + Y));
fprintf('Centred via (-1)^(x+y) equals fftshift: %d\n', max(max(abs(Fc - fftshift(fft2(f))))) < 1e-9);

S = log(1 + abs(Fc));                             % log-magnitude for display
disp('Input image:'); disp(art(f));
disp('Centred log spectrum (sinc pattern, wider along the short side):'); disp(art(S));
P = angle(F1);
fprintf('Phase at (0,1) = %.3f rad, |F(0,1)| = %.3f\n', P(1, 2), abs(F1(1, 2)));

% Inverse DFT recovers the image
fr = real(conj(WM) * F2 * conj(WN)) / (M * N);
fprintf('Inverse DFT reconstruction error: %.2e\n', max(abs(fr(:) - f(:))));
