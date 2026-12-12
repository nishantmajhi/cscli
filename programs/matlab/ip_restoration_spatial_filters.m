% Course: CSC332 Image Processing
% Unit 4: Restoration in the presence of noise only - mean filters
% Arithmetic, geometric, harmonic and contraharmonic (order Q) means, plus
% the midpoint and alpha-trimmed mean, applied to Gaussian, salt and pepper noise.
% Contraharmonic Q > 0 removes pepper, Q < 0 removes salt.
% Run: octave --no-gui --quiet ip_restoration_spatial_filters.m   (or run in MATLAB)

rand('seed', 21); randn('seed', 21);
f = 80 * ones(32); f(9:24, 9:24) = 170;
[M, N] = size(f);
gauss = f + 25 * randn(M, N);
pepper = f; pepper(rand(M, N) < 0.1) = 0;
salt = f;  salt(rand(M, N) < 0.1) = 255;
imgs = {gauss, pepper, salt};
inames = {'Gaussian', 'pepper', 'salt'};

fnames = {'arithmetic', 'geometric', 'harmonic', 'contraharm Q=1.5', ...
          'contraharm Q=-1.5', 'midpoint', 'alpha-trim d=2'};
fprintf('%-18s %10s %10s %10s\n', 'MSE of filter', inames{:});
mse = zeros(numel(fnames), 3);
for i = 1:3
  g = max(imgs{i}, 1);                       % avoid 0 in log / division
  gp = g([1 1:M M], [1 1:N N]);
  out = zeros(M, N, numel(fnames));
  for x = 1:M
    for y = 1:N
      w = gp(x:x+2, y:y+2); w = w(:); mn = 9;
      out(x, y, 1) = mean(w);
      out(x, y, 2) = exp(mean(log(w)));                       % prod^(1/mn)
      out(x, y, 3) = mn / sum(1 ./ w);
      out(x, y, 4) = sum(w.^2.5) / sum(w.^1.5);
      out(x, y, 5) = sum(w.^-0.5) / sum(w.^-1.5);
      out(x, y, 6) = (max(w) + min(w)) / 2;
      s = sort(w); out(x, y, 7) = mean(s(2:end-1));             % drop d/2 each end
    end
  end
  for k = 1:numel(fnames)
    r = out(:, :, k); mse(k, i) = mean((r(:) - f(:)).^2);
  end
end
fprintf('%-18s %10.1f %10.1f %10.1f\n', 'noisy input', ...
        mean((gauss(:) - f(:)).^2), mean((pepper(:) - f(:)).^2), mean((salt(:) - f(:)).^2));
for k = 1:numel(fnames)
  fprintf('%-18s %10.1f %10.1f %10.1f\n', fnames{k}, mse(k, :));
end
disp('Note: Q > 0 cleans pepper but worsens salt; Q < 0 does the opposite.');
