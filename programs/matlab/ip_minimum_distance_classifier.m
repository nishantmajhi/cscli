% Course: CSC332 Image Processing
% Unit 7: Patterns and pattern classes - decision-theoretic minimum distance classifier
% Pattern vectors x = (area, perimeter^2/area) for two object classes; each class
% is represented by its mean vector m_j, and d_j(x) = x'm_j - m_j'm_j / 2
% (largest wins). The decision boundary d_1 - d_2 = 0 is a line.
% Run: octave --no-gui --quiet ip_minimum_distance_classifier.m   (or run in MATLAB)

randn('seed', 13);
% Training data: class 1 "coins" (round, compact), class 2 "keys" (elongated)
n = 15;
X1 = [100 + 15 * randn(n, 1), 12.6 + 0.4 * randn(n, 1)];
X2 = [140 + 20 * randn(n, 1), 22.0 + 2.0 * randn(n, 1)];
m1 = mean(X1)'; m2 = mean(X2)';
fprintf('Class means: m1 = (%.2f, %.2f), m2 = (%.2f, %.2f)\n', m1, m2);

d = @(x, m) x * m - 0.5 * (m' * m);          % decision function (x is a row vector)
w = m1 - m2; b = -0.5 * (m1' * m1 - m2' * m2);
fprintf('Decision boundary d12(x) = %.3f x1 + %.3f x2 + %.3f = 0\n', w, b);

% Test patterns
T = [105 12.9; 150 20.5; 118 14.0; 105 20.0; 128 13.0];
truth = [1 2 1 2 1];
fprintf('\n   area  compact    d1         d2      class  (true)\n');
for i = 1:size(T, 1)
  d1 = d(T(i, :), m1); d2 = d(T(i, :), m2);
  cls = 1 + (d2 > d1);
  fprintf('%7.1f %7.2f %10.1f %10.1f   %d      (%d)\n', T(i, :), d1, d2, cls, truth(i));
end
% Resubstitution accuracy on the training set
pred = 1 + (([X1; X2] * m2 - 0.5 * (m2' * m2)) > ([X1; X2] * m1 - 0.5 * (m1' * m1)));
fprintf('Training accuracy: %.1f%%\n', 100 * mean(pred == [ones(n, 1); 2 * ones(n, 1)]));
% Features on very different scales let area dominate the distance;
% standardize each feature (z-score with training mean and sd) and retrain
mu = mean([X1; X2]); sg = std([X1; X2]);
Z1 = (X1 - repmat(mu, n, 1)) ./ repmat(sg, n, 1); Z2 = (X2 - repmat(mu, n, 1)) ./ repmat(sg, n, 1);
z1 = mean(Z1)'; z2 = mean(Z2)'; Zt = (T - repmat(mu, size(T, 1), 1)) ./ repmat(sg, size(T, 1), 1);
pt = 1 + ((Zt * z2 - 0.5 * (z2' * z2)) > (Zt * z1 - 0.5 * (z1' * z1)));
pz = 1 + (([Z1; Z2] * z2 - 0.5 * (z2' * z2)) > ([Z1; Z2] * z1 - 0.5 * (z1' * z1)));
fprintf('After standardizing: test classes %s (true %s), training accuracy %.1f%%\n', ...
        mat2str(pt'), mat2str(truth), 100 * mean(pz == [ones(n, 1); 2 * ones(n, 1)]));
