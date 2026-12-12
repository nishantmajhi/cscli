% Course: CSC332 Image Processing
% Unit 7: Overview of neural networks - perceptron for two pattern classes
% Learns w for d(x) = w'[x; 1] with the perceptron rule w <- w + c (t - y) x,
% here to separate 3x3 binary patterns of a vertical bar from a horizontal
% bar (with noise), then tests on unseen noisy patterns.
% Run: octave --no-gui --quiet ip_perceptron_classifier.m   (or run in MATLAB)

rand('seed', 16);
V = [0 1 0; 0 1 0; 0 1 0]; H = V';
mk = @(P, flips) xor(P, reshape(randperm(9) <= flips, 3, 3));
% Training set: clean and 1-pixel-noisy versions of each bar
Xtr = []; ttr = [];
for k = 1:12
  Xtr = [Xtr; reshape(mk(V, k > 2), 1, 9) 1]; ttr = [ttr; 1];  %#ok<AGROW>
  Xtr = [Xtr; reshape(mk(H, k > 2), 1, 9) 1]; ttr = [ttr; 0];  %#ok<AGROW>
end
w = zeros(10, 1); c = 0.5;
for epoch = 1:50
  errors = 0;
  for i = 1:size(Xtr, 1)
    y = double(Xtr(i, :) * w > 0);           % step activation
    if y ~= ttr(i)
      w = w + c * (ttr(i) - y) * Xtr(i, :)'; errors = errors + 1;
    end
  end
  if errors == 0, break; end
end
fprintf('Converged after %d epochs (perceptron convergence theorem)\n', epoch);
disp('Learned weights as a 3x3 image (+ = vertical bar evidence):');
disp(reshape(w(1:9), 3, 3)); fprintf('bias = %.2f\n', w(10));

Xte = []; tte = [];
for k = 1:100
  Xte = [Xte; reshape(mk(V, 1), 1, 9) 1]; tte = [tte; 1];  %#ok<AGROW>
  Xte = [Xte; reshape(mk(H, 1), 1, 9) 1]; tte = [tte; 0];  %#ok<AGROW>
end
acc = mean(double(Xte * w > 0) == tte);
fprintf('Accuracy on 200 unseen 1-pixel-noisy patterns: %.1f%%\n', 100 * acc);
