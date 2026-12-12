% Course: CSC332 Image Processing
% Colour image processing: RGB, CMY(K), HSI and YCbCr colour models
% Converts a few colours between models with the textbook formulas (RGB in
% [0,1]), converts back, and shows that an RGB image is an M x N x 3 array
% whose luminance can be computed per pixel.
% Run: octave --no-gui --quiet ip_color_models.m   (or run in MATLAB)

cols = [1 0 0; 0 1 0; 0 0 1; 1 1 0; 0.5 0.5 0.5; 0.8 0.4 0.2];
names = {'red', 'green', 'blue', 'yellow', 'grey', 'orange'};
fprintf('%-7s %-17s %-17s %-22s %-20s\n', 'colour', 'RGB', 'CMY', 'HSI (H deg, S, I)', 'Y Cb Cr (8-bit)');
for k = 1:size(cols, 1)
  R = cols(k, 1); G = cols(k, 2); B = cols(k, 3);
  CMY = 1 - [R G B];
  % RGB -> HSI
  num = 0.5 * ((R - G) + (R - B));
  den = sqrt((R - G)^2 + (R - B) * (G - B));
  theta = acosd(min(max(num / (den + eps), -1), 1));
  if B > G, Hd = 360 - theta; else, Hd = theta; end
  I = (R + G + B) / 3;
  S = 1 - 3 * min([R G B]) / (R + G + B + eps);
  if S < 1e-12, Hd = 0; S = 0; end                          % hue undefined for greys
  % RGB -> YCbCr (ITU-R BT.601, 8-bit)
  Y  = 16  + 65.481 * R + 128.553 * G + 24.966 * B;
  Cb = 128 - 37.797 * R - 74.203 * G + 112.0 * B;
  Cr = 128 + 112.0 * R - 93.786 * G - 18.214 * B;
  % HSI -> RGB (sector formulas) to check the round trip
  h = Hd;
  if h < 120,     b = I * (1 - S); r = I * (1 + S * cosd(h) / cosd(60 - h)); g = 3 * I - (r + b);
  elseif h < 240, h = h - 120; r = I * (1 - S); g = I * (1 + S * cosd(h) / cosd(60 - h)); b = 3 * I - (r + g);
  else,           h = h - 240; g = I * (1 - S); b = I * (1 + S * cosd(h) / cosd(60 - h)); r = 3 * I - (g + b);
  end
  fprintf('%-7s (%.1f %.1f %.1f)   (%.1f %.1f %.1f)   (%6.1f %.3f %.3f)   (%5.1f %5.1f %5.1f)  back %s\n', ...
          names{k}, R, G, B, CMY, Hd, S, I, Y, Cb, Cr, mat2str(round([r g b] * 100) / 100));
end
K = min(1 - cols, [], 2);
fprintf('\nCMYK black component K = min(C,M,Y): %s\n', mat2str(K'));

% An RGB image is an M x N x 3 array; luminance Y = 0.299 R + 0.587 G + 0.114 B
img = zeros(4, 6, 3);
img(:, 1:2, 1) = 1; img(:, 3:4, 2) = 1; img(:, 5:6, 3) = 1; img(3:4, :, :) = img(3:4, :, :) * 0.5;
Ylum = 0.299 * img(:, :, 1) + 0.587 * img(:, :, 2) + 0.114 * img(:, :, 3);
fprintf('RGB image size: %s\n', mat2str(size(img)));
disp('Luminance of the image (green looks brightest):'); disp(round(Ylum * 1000) / 1000);
