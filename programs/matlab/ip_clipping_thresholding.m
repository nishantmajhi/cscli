% Course: CSC332 Image Processing
% Unit 2: Point operations - clipping and thresholding
% Clipping keeps values between a and b (stretching that band) and maps the
% rest to 0 / 255; thresholding produces a binary image s = 255 if r >= T.
% Run: octave --no-gui --quiet ip_clipping_thresholding.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

[X, Y] = meshgrid(1:32, 1:14);
r = uint8(40 + 3 * X + 60 * ((X - 10).^2 + (Y - 7).^2 < 25));
disp('Input:'); disp(art(r));

a = 80; b = 150; rd = double(r);
clip = zeros(size(rd));
clip(rd >= a & rd <= b) = (rd(rd >= a & rd <= b) - a) / (b - a) * 255;
clip(rd > b) = 255;
fprintf('Clipping with a = %d, b = %d:\n', a, b); disp(art(uint8(clip)));

T = 120;
bw = uint8(255 * (rd >= T));
fprintf('Thresholding at T = %d: %d of %d pixels are white\n', T, nnz(bw), numel(bw));
disp(art(bw));
