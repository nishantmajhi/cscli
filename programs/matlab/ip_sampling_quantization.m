% Course: CSC332 Image Processing
% Unit 1: Sampling and Quantization
% Spatial sampling (reducing resolution by keeping every k-th pixel or by
% block averaging) and intensity quantization to fewer grey levels (false
% contouring), with the mean squared error of each.
% Run: octave --no-gui --quiet ip_sampling_quantization.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

% Continuous scene sampled on a 32 x 32 grid: smooth radial pattern
[X, Y] = meshgrid(linspace(-1, 1, 32));
f = uint8(127.5 + 127.5 * cos(6 * sqrt(X.^2 + Y.^2)));
disp('Original 32x32 image:'); disp(art(f));

% Spatial sampling: keep every 2nd / 4th sample
for k = [2 4]
  s = f(1:k:end, 1:k:end);
  fprintf('Sampled every %d pixels -> %d x %d\n', k, size(s, 1), size(s, 2));
  disp(art(s));
end

% Down-sampling by block averaging (anti-aliasing) then replicating back
k = 4;
blk = zeros(32 / k);
for i = 1:32 / k
  for j = 1:32 / k
    b = double(f((i-1)*k+1:i*k, (j-1)*k+1:j*k));
    blk(i, j) = mean(b(:));
  end
end
back = kron(blk, ones(k));               % pixel replication to original size
fprintf('Block-average 8x8 then replicate: MSE = %.2f\n', mean((back(:) - double(f(:))).^2));

% Quantization to L grey levels: q = floor(f / (256/L)) * (256/L) + (256/L)/2
fprintf('\nGrey-level quantization:\n');
for bits = [8 4 2 1]
  L = 2^bits; step = 256 / L;
  q = floor(double(f) / step) * step + step / 2;
  q = min(q, 255);
  fprintf('  %d bits (L = %3d): %3d distinct levels, MSE = %8.2f\n', ...
          bits, L, numel(unique(q)), mean((q(:) - double(f(:))).^2));
end
q = floor(double(f) / 128) * 128 + 64;
disp('1-bit quantized image (false contouring is extreme):'); disp(art(q));
