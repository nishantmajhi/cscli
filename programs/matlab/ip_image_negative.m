% Course: CSC332 Image Processing
% Unit 2: Point operations - digital negative s = (L - 1) - r
% Applies the negative to a synthetic image (useful for enhancing white
% detail in dark regions, e.g. medical images) and shows the mapping table.
% Run: octave --no-gui --quiet ip_image_negative.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

[X, Y] = meshgrid(1:24, 1:16);
r = uint8(20 + 8 * X);                              % horizontal gradient
r((X - 8).^2 + (Y - 8).^2 < 20) = 250;              % bright blob
L = 256;
s = uint8((L - 1) - double(r));

disp('Original:'); disp(art(r));
disp('Negative:'); disp(art(s));
fprintf('r :'); fprintf(' %3d', 0:51:255); fprintf('\n');
fprintf('s :'); fprintf(' %3d', 255 - (0:51:255)); fprintf('\n');
fprintf('Mean before %.2f, after %.2f (sum = %d)\n', mean(double(r(:))), ...
        mean(double(s(:))), L - 1);
fprintf('Negative of negative equals original: %d\n', isequal(255 - s, r));
