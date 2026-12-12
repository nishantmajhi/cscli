% Course: CSC332 Image Processing
% Unit 2: Bit plane slicing
% Splits an 8-bit image into its 8 binary bit planes with bitget, shows that
% the higher planes carry the visual structure, and reconstructs the image
% from the top k planes.
% Run: octave --no-gui --quiet ip_bit_plane_slicing.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

rand('seed', 3);
[X, Y] = meshgrid(1:32, 1:12);
f = uint8(min(255, 7 * X + 60 * ((X - 16).^2 + (Y - 6).^2 < 20) + floor(6 * rand(12, 32))));
fprintf('Pixel f(6,16) = %d = %s in binary\n', f(6, 16), dec2bin(f(6, 16), 8));

planes = zeros([size(f) 8]);
for b = 1:8
  planes(:, :, b) = bitget(f, b);      % b = 1 is LSB, b = 8 is MSB
end
for b = [8 7 6 1]
  fprintf('Bit plane %d (%d ones):\n', b, nnz(planes(:, :, b)));
  disp(art(255 * planes(:, :, b)));
end

fprintf('Reconstruction from the top k planes:\n');
for k = [1 2 4 8]
  g = zeros(size(f));
  for b = 9 - k:8
    g = g + planes(:, :, b) * 2^(b - 1);
  end
  fprintf('  top %d planes: MSE = %8.2f\n', k, mean((g(:) - double(f(:))).^2));
end
