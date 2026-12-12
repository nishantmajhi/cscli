% Course: CSC332 Image Processing
% Unit 2: Point operations - intensity (grey) level slicing
% Highlights a band of grey levels [A, B]: (1) without background (others
% set to a low value) and (2) with background preserved.
% Run: octave --no-gui --quiet ip_intensity_level_slicing.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

[X, Y] = meshgrid(1:32, 1:14);
r = uint8(8 * X - 8);                               % ramp 0..248
r((X - 24).^2 + (Y - 7).^2 < 16) = 120;             % object with level 120
A = 100; B = 140; rd = double(r);
band = rd >= A & rd <= B;

s1 = uint8(20 * ones(size(rd))); s1(band) = 255;
s2 = r; s2(band) = 255;
disp('Input:'); disp(art(r));
fprintf('Slicing [%d, %d] without background:\n', A, B); disp(art(s1));
disp('Slicing with background preserved:'); disp(art(s2));
fprintf('%d pixels fall in the selected band\n', nnz(band));
