% Course: CSC332 Image Processing
% Unit 4: Image compression - inter-frame (temporal predictive) coding
% A sequence of frames with a moving object: sending the frame difference
% (and better, a motion-compensated difference found by block matching)
% needs far fewer non-zero values than sending every frame.
% Run: octave --no-gui --quiet ip_interframe_coding.m   (or run in MATLAB)

M = 32; N = 32; T = 5;
frames = zeros(M, N, T);
[X, Y] = meshgrid(1:N, 1:M);
bg = 50 + round(20 * sin(X / 5));                       % static textured background
for t = 1:T
  fr = bg; fr(10:17, (4:11) + 3 * (t - 1)) = 200;       % 8x8 block moving right 3 px
  frames(:, :, t) = fr;
end
entropy = @(v) -sum(nonzeros(histc(v(:), unique(v(:))) / numel(v)) .* ...
                log2(nonzeros(histc(v(:), unique(v(:))) / numel(v))));

fprintf('frame  nonzero(intra)  nonzero(diff)  nonzero(motion comp)  motion\n');
for t = 2:T
  cur = frames(:, :, t); prev = frames(:, :, t - 1);
  d = cur - prev;                                        % frame difference
  % block matching for the 8x8 block at rows 10:17 (search +-4 px horizontally)
  best = inf; mv = 0;
  blk = cur(10:17, (4:11) + 3 * (t - 1));
  for dx = -4:4
    c0 = 4 + 3 * (t - 1) + dx;
    if c0 < 1 || c0 + 7 > N, continue; end
    sad = sum(sum(abs(blk - prev(10:17, c0:c0+7))));   % sum of absolute differences
    if sad < best, best = sad; mv = dx; end
  end
  pred = prev; pred(10:17, :) = 0; pred(10:17, :) = prev(10:17, :);
  pred(10:17, (4:11) + 3 * (t - 1)) = prev(10:17, (4:11) + 3 * (t - 1) + mv);
  % uncovered background is predicted from the static background
  cols = setdiff(1:N, (4:11) + 3 * (t - 1));
  pred(10:17, cols) = bg(10:17, cols);
  mc = cur - pred;
  fprintf('%4d %14d %14d %20d     dx = %+d\n', t, nnz(cur), nnz(d), nnz(mc), -mv);
end
fprintf('\nEntropy: frame %.2f bits/pixel, frame difference %.2f bits/pixel\n', ...
        entropy(frames(:, :, T)), entropy(frames(:, :, T) - frames(:, :, T - 1)));
rec = frames(:, :, 1);
for t = 2:T, rec = rec + (frames(:, :, t) - frames(:, :, t - 1)); end
fprintf('Decoder rebuilds the last frame from frame 1 + differences: %d\n', isequal(rec, frames(:, :, T)));
