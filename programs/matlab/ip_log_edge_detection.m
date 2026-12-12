% Course: CSC332 Image Processing
% Unit 6: Edge detection - Laplacian of Gaussian (Marr-Hildreth)
% Builds the LoG kernel del2 G = ((x^2+y^2-2s^2)/s^4) e^{-(x^2+y^2)/2s^2},
% filters the image (smoothing + second derivative in one mask) and marks
% zero crossings whose slope exceeds a threshold.
% Run: octave --no-gui --quiet ip_log_edge_detection.m   (or run in MATLAB)


show = @(B) disp(char('.' + B * ('#' - '.')));
randn('seed', 5);
[X, Y] = meshgrid(1:40, 1:20);
f = 50 + 150 * (abs(X - 12) <= 6 & abs(Y - 10.5) <= 5) + 120 * ((X - 29).^2 + (Y - 10.5).^2 <= 30);
f = f + 6 * randn(size(f));

sigma = 1.5; h = ceil(3 * sigma);
[x, y] = meshgrid(-h:h);
r2 = x.^2 + y.^2;
LoG = (r2 - 2 * sigma^2) / sigma^4 .* exp(-r2 / (2 * sigma^2));
LoG = LoG - mean(LoG(:));                 % make it sum to zero (flat areas -> 0)
fprintf('LoG kernel %dx%d, sigma %.1f, sum %.1e, centre %.3f (Mexican hat)\n', ...
        2*h+1, 2*h+1, sigma, sum(LoG(:)), LoG(h+1, h+1));
fprintf('Centre row of the kernel: %s\n', mat2str(round(LoG(h+1, :) * 1000) / 1000));

% Replicate the border by h pixels so the image edge does not create false edges
[M, N] = size(f);
fp = f([ones(1, h) 1:M M * ones(1, h)], [ones(1, h) 1:N N * ones(1, h)]);
g = conv2(fp, LoG, 'valid');              % same size as f
T = 0.2 * max(abs(g(:)));
Z = false(size(g));
for i = 2:M - 1
  for j = 2:N - 1
    % a zero crossing: this pixel is positive, a 4-neighbour is negative and
    % the jump between them is large (weak crossings are due to noise)
    nb = [g(i-1, j) g(i+1, j) g(i, j-1) g(i, j+1)];
    Z(i, j) = g(i, j) > 0 && any(nb < 0 & g(i, j) - nb > T);
  end
end
fprintf('Zero crossings with threshold %.1f: %d pixels (closed contours)\n', T, nnz(Z));
show(Z);
