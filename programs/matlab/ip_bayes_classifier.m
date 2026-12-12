% Course: CSC332 Image Processing
% Unit 7: Decision-theoretic methods - Bayes classifier for Gaussian classes
% d_j(x) = ln P(w_j) - 0.5 ln|C_j| - 0.5 (x - m_j)' C_j^-1 (x - m_j);
% applied to classify pixels of a two-band (multispectral) image into
% water / vegetation / soil from training samples.
% Run: octave --no-gui --quiet ip_bayes_classifier.m   (or run in MATLAB)

randn('seed', 14);
names = {'water', 'vegetation', 'soil'};
mu = [30 20; 60 150; 120 100];                 % (band 1, band 2) means
sd = [5 5; 10 15; 12 10];
% Training samples
n = 50; m = zeros(3, 2); C = zeros(2, 2, 3);
for j = 1:3
  S = repmat(mu(j, :), n, 1) + randn(n, 2) .* repmat(sd(j, :), n, 1);
  m(j, :) = mean(S);
  C(:, :, j) = cov(S);
  fprintf('%-10s mean (%.1f, %.1f), covariance [%.1f %.1f; %.1f %.1f]\n', names{j}, m(j, :), C(:, :, j));
end
P = [0.2 0.5 0.3];                              % prior probabilities

% A 10x20 "image": left water, middle vegetation, right soil
truth = [ones(10, 6) 2 * ones(10, 8) 3 * ones(10, 6)];
img = zeros(10, 20, 2);
for b = 1:2
  img(:, :, b) = reshape(mu(truth(:), b) + randn(200, 1) .* sd(truth(:), b), 10, 20);
end
X = reshape(img, [], 2);
D = zeros(size(X, 1), 3);
for j = 1:3
  Xc = X - repmat(m(j, :), size(X, 1), 1);
  D(:, j) = log(P(j)) - 0.5 * log(det(C(:, :, j))) - 0.5 * sum((Xc / C(:, :, j)) .* Xc, 2);
end
[~, cls] = max(D, [], 2);
cls = reshape(cls, 10, 20);
sym = 'WVS';
disp('Classified image (W = water, V = vegetation, S = soil):');
for r = 1:10, fprintf('  %s\n', sym(cls(r, :))); end
fprintf('Accuracy: %.1f%%\n', 100 * mean(cls(:) == truth(:)));
conf = accumarray([truth(:) cls(:)], 1, [3 3]);
disp('Confusion matrix (rows = true, columns = predicted):'); disp(conf);
