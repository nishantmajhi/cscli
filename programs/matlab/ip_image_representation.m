% Course: CSC332 Image Processing
% Unit 1: Introduction - digital image and a simple image model f = i * r
% Builds a synthetic grey-level image as a matrix, shows its size, data type,
% pixel values and an ASCII rendering; forms an image from illumination x
% reflectance and builds an RGB image as an M x N x 3 array.
% Run: octave --no-gui --quiet ip_image_representation.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';                          % dark -> bright characters
art  = @(I) ramp(1 + round(9 * double(I) / 255));

% A 16 x 16 8-bit image: dark background, bright square, mid-grey disc
[X, Y] = meshgrid(1:16, 1:16);
f = 30 * ones(16, 16);
f(4:8, 3:7) = 220;
f((X - 11).^2 + (Y - 11).^2 <= 9) = 130;
f = uint8(f);

fprintf('Image size M x N = %d x %d, class %s\n', size(f, 1), size(f, 2), class(f));
fprintf('Intensity range [%d, %d]; L = 2^8 = 256 grey levels\n', min(f(:)), max(f(:)));
fprintf('Pixel f(5,5) = %d (row 5, column 5)\n', f(5, 5));
fprintf('Storage needed: M*N*k = %d x %d x 8 = %d bits\n', 16, 16, 16 * 16 * 8);
disp('Top-left 6x6 block of pixel values:'); disp(f(1:6, 1:6));
disp('ASCII view:'); disp(art(f));

% Simple image model: f(x,y) = i(x,y) * r(x,y), 0 < i < inf, 0 < r < 1
illum = repmat(linspace(50, 255, 16), 16, 1);       % light from the right
refl  = 0.2 + 0.7 * (double(f) > 100);              % objects reflect more
g = uint8(illum .* refl);
disp('Image formed by illumination x reflectance (brighter to the right):');
disp(art(g));

% Colour image: third dimension holds R, G, B planes
rgb = zeros(4, 4, 3, 'uint8');
rgb(:, :, 1) = 255;  rgb(3:4, :, 2) = 255;          % red top, yellow bottom
fprintf('RGB image size: %s, pixel (3,1) = [%d %d %d]\n', mat2str(size(rgb)), ...
        rgb(3, 1, 1), rgb(3, 1, 2), rgb(3, 1, 3));

% Binary image and double image conversions
bw = f > 100;
fprintf('Binary image: class %s, %d foreground pixels\n', class(bw), nnz(bw));
d = double(f) / 255;
fprintf('Normalised double image range: [%.3f, %.3f]\n', min(d(:)), max(d(:)));
