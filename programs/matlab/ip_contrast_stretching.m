% Course: CSC332 Image Processing
% Unit 2: Point operations - contrast stretching
% (a) min-max linear stretching to the full range 0..255 and (b) piecewise
% linear stretching with control points (r1,s1), (r2,s2).
% Run: octave --no-gui --quiet ip_contrast_stretching.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

rand('seed', 1);  % reproducible (works in Octave and MATLAB)
[X, Y] = meshgrid(1:32, 1:14);
r = 100 + 25 * ((X - 16).^2 + (Y - 7).^2 < 30) + 10 * (X > 24) + round(4 * rand(14, 32));
r = uint8(r);                                   % low-contrast image in [100, 139]
fprintf('Input range [%d, %d]\n', min(r(:)), max(r(:)));
disp('Low contrast input:'); disp(art(r));

% (a) min-max stretching
rd = double(r); rmin = min(rd(:)); rmax = max(rd(:));
s1 = uint8((rd - rmin) / (rmax - rmin) * 255);
fprintf('Min-max stretched range [%d, %d]\n', min(s1(:)), max(s1(:)));
disp(art(s1));

% (b) piecewise linear with points (r1, s1) and (r2, s2)
r1 = 105; sa = 20; r2 = 130; sb = 235;
s2 = zeros(size(rd));
lo = rd < r1; mid = rd >= r1 & rd <= r2; hi = rd > r2;
s2(lo)  = sa / r1 * rd(lo);
s2(mid) = sa + (sb - sa) / (r2 - r1) * (rd(mid) - r1);
s2(hi)  = sb + (255 - sb) / (255 - r2) * (rd(hi) - r2);
s2 = uint8(s2);
fprintf('Piecewise linear (r1,s1)=(%d,%d), (r2,s2)=(%d,%d): range [%d, %d]\n', ...
        r1, sa, r2, sb, min(s2(:)), max(s2(:)));
disp(art(s2));
fprintf('Std. deviation (contrast): input %.2f, min-max %.2f, piecewise %.2f\n', ...
        std(rd(:)), std(double(s1(:))), std(double(s2(:))));
