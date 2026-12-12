% Course: CSC332 Image Processing
% Unit 2: Magnification by replication and by (bilinear) interpolation
% Zooms a small image by 2 using pixel replication (blocky) and by linear
% interpolation between neighbours (smooth), then by a non-integer factor.
% Run: octave --no-gui --quiet ip_zoom_replication_interpolation.m   (or run in MATLAB)

f = [10 50 90; 130 170 210; 250 200 150];
disp('Original 3x3:'); disp(f);

% Replication: every pixel becomes a k x k block
k = 2;
rep = f(ceil((1:3 * k) / k), ceil((1:3 * k) / k));
disp('Zoom x2 by replication (6x6):'); disp(rep);

% Linear interpolation zoom (2N-1 x 2N-1): insert averages between pixels
[M, N] = size(f);
Z = zeros(2 * M - 1, 2 * N - 1);
Z(1:2:end, 1:2:end) = f;
Z(1:2:end, 2:2:end) = (Z(1:2:end, 1:2:end-2) + Z(1:2:end, 3:2:end)) / 2;   % rows
Z(2:2:end, :) = (Z(1:2:end-2, :) + Z(3:2:end, :)) / 2;                       % columns
disp('Zoom by linear interpolation (5x5):'); disp(Z);

% General bilinear interpolation to any size (here 3x3 -> 4x4)
out = 4; B = zeros(out);
for i = 1:out
  for j = 1:out
    x = 1 + (i - 1) * (M - 1) / (out - 1);         % map back to input coords
    y = 1 + (j - 1) * (N - 1) / (out - 1);
    x0 = min(floor(x), M - 1); y0 = min(floor(y), N - 1);
    a = x - x0; b = y - y0;
    B(i, j) = (1-a)*(1-b)*f(x0,y0) + a*(1-b)*f(x0+1,y0) + (1-a)*b*f(x0,y0+1) + a*b*f(x0+1,y0+1);
  end
end
disp('Bilinear resize to 4x4:'); disp(round(B * 100) / 100);
[Xi, Yi] = meshgrid(linspace(1, 3, 4));
fprintf('Matches interp2(..., ''linear''): %d\n', max(max(abs(B - interp2(f, Xi, Yi, 'linear')))) < 1e-9);
