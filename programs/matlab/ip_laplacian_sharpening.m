% Course: CSC332 Image Processing
% Unit 2: Spatial high-pass filtering - the Laplacian filter
% del2 f = f(x+1,y)+f(x-1,y)+f(x,y+1)+f(x,y-1)-4f(x,y); sharpening with
% g = f - del2 f (centre negative mask), with the 4- and 8-neighbour masks.
% Run: octave --no-gui --quiet ip_laplacian_sharpening.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * min(max(double(I), 0), 255) / 255));

% A blurred step: ramp edges that sharpening should steepen
f = 50 * ones(12, 32); f(:, 17:end) = 200;
f = conv2(f, ones(1, 5) / 5, 'same'); f(:, [1 2]) = 50; f(:, [31 32]) = 200;
disp('Blurred input (row 6):'); disp(round(f(6, 11:22)));

lap4 = [0 1 0; 1 -4 1; 0 1 0];
lap8 = [1 1 1; 1 -8 1; 1 1 1];
[M, N] = size(f);
fp = f([1 1:M M], [1 1:N N]);
for m = {lap4, lap8}
  w = m{1}; L = zeros(M, N);
  for x = 1:M
    for y = 1:N
      L(x, y) = sum(sum(w .* fp(x:x + 2, y:y + 2)));
    end
  end
  g = min(max(f - L, 0), 255);            % centre coefficient negative -> subtract
  fprintf('\nMask:\n'); disp(w);
  fprintf('Laplacian (row 6):   %s\n', mat2str(round(L(6, 11:22))));
  fprintf('Sharpened (row 6):   %s\n', mat2str(round(g(6, 11:22))));
  fprintf('Max edge slope: input %.0f -> sharpened %.0f per pixel\n', ...
          max(abs(diff(f(6, :)))), max(abs(diff(g(6, :)))));
end
disp('Sharpened image (overshoot on both sides of the edge):'); disp(art(g));
