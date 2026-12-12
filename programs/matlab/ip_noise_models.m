% Course: CSC332 Image Processing
% Unit 4: Noise models and estimation of noise parameters
% Generates Gaussian, Rayleigh, Erlang (gamma), exponential, uniform and
% salt-and-pepper noise from uniform random numbers, then estimates the mean
% and variance of the noise from a flat image strip, as done in practice.
% Run: octave --no-gui --quiet ip_noise_models.m   (or run in MATLAB)

rand('seed', 11); randn('seed', 11);
n = 20000;                                         % samples per model
a = 0; b = 20;                                     % model parameters
u = rand(1, n);
noise.gaussian    = 10 + 15 * randn(1, n);                      % mean 10, sd 15
noise.rayleigh    = a + sqrt(-b * log(1 - u));                  % inverse CDF
noise.erlang      = sum(-log(rand(3, n)), 1) / 0.2;             % b = 3, a = 0.2
noise.exponential = -log(1 - rand(1, n)) / 0.1;                 % a = 0.1
noise.uniform     = 20 + 40 * rand(1, n);                       % on [20, 60]
theory = [10 225; a + sqrt(pi * b / 4) b * (4 - pi) / 4; 3/0.2 3/0.04; ...
          10 100; 40 40^2/12];
names = fieldnames(noise);
fprintf('%-12s %9s %9s %11s %11s\n', 'model', 'mean', 'theory', 'variance', 'theory');
for k = 1:numel(names)
  x = noise.(names{k});
  fprintf('%-12s %9.3f %9.3f %11.3f %11.3f\n', names{k}, mean(x), theory(k, 1), var(x), theory(k, 2));
  % text histogram of 10 bins
  [cnt, ctr] = hist(x, 10);
  fprintf('   histogram: %s\n', mat2str(round(cnt / n * 100)));
end

% Salt-and-pepper (impulse) noise with Pa = Pb = 0.05
f = 128 * ones(40, 40);
r = rand(size(f)); g = f; g(r < 0.05) = 0; g(r > 0.95) = 255;
fprintf('\nImpulse noise: pepper %.3f, salt %.3f (expected 0.05 each)\n', ...
        mean(g(:) == 0), mean(g(:) == 255));

% Estimating noise from a flat (constant) region of a noisy image
img = 100 * ones(64); img(20:44, 20:44) = 180;
noisy = img + 12 * randn(size(img));
strip = noisy(2:15, 2:60);                          % background patch only
fprintf('Estimated from flat strip: mean %.2f (true 100), sd %.2f (true 12)\n', ...
        mean(strip(:)), std(strip(:)));
