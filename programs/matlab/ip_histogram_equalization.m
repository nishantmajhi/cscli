% Course: CSC332 Image Processing
% Unit 2: Histogram equalization
% s_k = round((L-1) * sum_{j<=k} p(r_j)): maps grey levels through the
% cumulative distribution so the output histogram is (nearly) flat. Shows the
% classic 3-bit 64x64 textbook example and a low-contrast image.
% Run: octave --no-gui --quiet ip_histogram_equalization.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

% Textbook example (Gonzalez & Woods): L = 8, MN = 4096
nk = [790 1023 850 656 329 245 122 81];
L = 8; pr = nk / sum(nk); cdf = cumsum(pr);
sk = round((L - 1) * cdf);
fprintf(' rk    nk   p(rk)   cdf    sk\n');
for k = 1:L
  fprintf('%3d %5d  %.3f  %.3f  %3d\n', k - 1, nk(k), pr(k), cdf(k), sk(k));
end
ps = accumarray(sk' + 1, pr', [L 1])';
fprintf('Equalized histogram p(sk):'); fprintf(' %.3f', ps); fprintf('\n\n');

% 8-bit low-contrast image
rand('seed', 2);
[X, Y] = meshgrid(1:32, 1:14);
f = uint8(90 + 30 * (X / 32) + 15 * ((X - 10).^2 + (Y - 7).^2 < 20) + 5 * rand(14, 32));
h = accumarray(double(f(:)) + 1, 1, [256 1]);
T = round(255 * cumsum(h) / numel(f));        % transformation function
g = uint8(T(double(f) + 1));                   % look-up table
fprintf('Input range [%d, %d], std %.2f\n', min(f(:)), max(f(:)), std(double(f(:))));
disp(art(f));
fprintf('Equalized range [%d, %d], std %.2f\n', min(g(:)), max(g(:)), std(double(g(:))));
disp(art(g));
hg = accumarray(floor(double(g(:)) / 32) + 1, 1, [8 1])';
fprintf('Output histogram in 8 bins of 32 levels: %s\n', mat2str(hg));
