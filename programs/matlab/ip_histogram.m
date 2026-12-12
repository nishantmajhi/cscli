% Course: CSC332 Image Processing
% Unit 2: Histogram processing - the image histogram h(rk) = nk
% Computes the histogram and normalized histogram p(rk) = nk / MN of dark,
% bright, low-contrast and high-contrast images by hand, and prints them.
% Run: octave --no-gui --quiet ip_histogram.m   (or run in MATLAB)

rand('seed', 7);
base = rand(24, 24);
imgs = {uint8(10 + 60 * base), uint8(180 + 70 * base), ...
        uint8(110 + 40 * base), uint8(255 * base)};
names = {'dark', 'bright', 'low contrast', 'high contrast'};

for k = 1:numel(imgs)
  f = imgs{k};
  h = zeros(1, 256);                       % h(r+1) = number of pixels with level r
  for v = f(:)'
    h(double(v) + 1) = h(double(v) + 1) + 1;
  end
  p = h / numel(f);                        % normalized histogram (sums to 1)
  fprintf('\n%s image: range [%d, %d], mean %.1f, sum p(rk) = %.3f\n', ...
          names{k}, min(f(:)), max(f(:)), mean(double(f(:))), sum(p));
  % Group the 256 bins into 16 bins of width 16 for a text bar chart
  h16 = sum(reshape(h, 16, 16), 1);
  for b = 1:16
    fprintf('  %3d-%3d | %s %d\n', (b - 1) * 16, b * 16 - 1, ...
            repmat('#', 1, round(h16(b) / 8)), h16(b));
  end
end
% Check against the built-in counter
f = imgs{4};
hc = histc(double(f(:)), 0:255)';
fprintf('\nHand-made histogram equals histc(): %d\n', isequal(hc, accumarray(double(f(:)) + 1, 1, [256 1])'));
