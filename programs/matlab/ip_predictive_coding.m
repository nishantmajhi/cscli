% Course: CSC332 Image Processing
% Unit 4: Image compression - lossless and lossy predictive (DPCM) coding
% Prediction f^(x,y) = round(alpha * f(x,y-1)); only the error e = f - f^ is
% coded. Its histogram is peaked at 0, so the entropy (bits/pixel) drops.
% Lossy DPCM quantizes e and predicts from the reconstructed pixels.
% Run: octave --no-gui --quiet ip_predictive_coding.m   (or run in MATLAB)

entropy = @(v) -sum(nonzeros(accumarray(v(:) - min(v(:)) + 1, 1) / numel(v)) .* ...
                log2(nonzeros(accumarray(v(:) - min(v(:)) + 1, 1) / numel(v))));
rand('seed', 4);
[X, Y] = meshgrid(1:64, 1:64);
f = round(120 + 50 * sin(X / 9) .* cos(Y / 13) + 4 * rand(64));     % smooth image

% Lossless: previous-pixel predictor along each row
pred = [f(:, 1) f(:, 1:end-1)]; pred(:, 1) = 0;   % first column sent as is
e = f - pred;
fprintf('Entropy of image:            %.3f bits/pixel\n', entropy(f));
fprintf('Entropy of prediction error: %.3f bits/pixel\n', entropy(e(:, 2:end)));
fprintf('Error histogram near 0 (e = -3..3): %s\n', ...
        mat2str(arrayfun(@(k) nnz(e(:, 2:end) == k), -3:3)));
dec = cumsum(e, 2);                               % decoder: f = e + previous
fprintf('Lossless decoding exact: %d\n', isequal(dec, f));

% 2-D predictor: average of left and upper neighbours
p2 = zeros(size(f)); p2(2:end, 2:end) = round((f(2:end, 1:end-1) + f(1:end-1, 2:end)) / 2);
e2 = f(2:end, 2:end) - p2(2:end, 2:end);
fprintf('Entropy with 2-D predictor:  %.3f bits/pixel\n', entropy(e2));

% Lossy DPCM with a uniform quantizer of step q (alpha = 1)
for q = [4 8 16]
  rec = zeros(size(f));
  for r = 1:size(f, 1)
    prev = 128;
    for c = 1:size(f, 2)
      d = f(r, c) - prev;
      dq = q * round(d / q);                      % quantized error (transmitted)
      rec(r, c) = prev + dq;                      % decoder's reconstruction
      prev = rec(r, c);                           % predict from reconstruction
    end
  end
  fprintf('Lossy DPCM step %2d: error levels %3d, RMSE %.2f\n', q, ...
          numel(unique(rec - [128 * ones(64, 1) rec(:, 1:end-1)])), sqrt(mean((rec(:) - f(:)).^2)));
end
