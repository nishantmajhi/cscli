% Course: CSC332 Image Processing
% Unit 7: Matching by correlation - template matching
% Slides a template w over the image and computes the normalized correlation
% coefficient gamma(x,y) in [-1, 1]; the maximum locates the object, and it
% is insensitive to brightness and contrast changes (unlike raw correlation).
% Run: octave --no-gui --quiet ip_template_matching.m   (or run in MATLAB)

randn('seed', 15);
w = [0 0 1 0 0; 0 1 1 1 0; 1 1 1 1 1; 0 1 1 1 0; 0 0 1 0 0] * 100 + 50;   % diamond template
f = 60 + 10 * randn(20, 30);
f(4:8, 6:10)  = 0.5 * w + 20;               % dim, low-contrast copy at (6,8)
f(13:17, 20:24) = w + 30;                   % bright copy at (15,22)
f(2:6, 22:26) = 255;                        % bright square (fools plain correlation)
[m, n] = size(w);
wz = w - mean(w(:));
G = -ones(size(f) - [m n] + 1); Rraw = G;
for x = 1:size(G, 1)
  for y = 1:size(G, 2)
    R = f(x:x+m-1, y:y+n-1);
    Rraw(x, y) = sum(sum(w .* R));                       % plain correlation
    Rz = R - mean(R(:));
    den = sqrt(sum(wz(:).^2) * sum(Rz(:).^2));
    if den > 0, G(x, y) = sum(sum(wz .* Rz)) / den; else, G(x, y) = 0; end  % flat region
  end
end
[~, i] = max(Rraw(:)); [rx, ry] = ind2sub(size(Rraw), i);
fprintf('Plain correlation peak at centre (%d,%d)  <- the bright square, wrong\n', rx + 2, ry + 2);
Gs = G;
for k = 1:2
  [v, i] = max(Gs(:)); [gx, gy] = ind2sub(size(Gs), i);
  fprintf('Normalized correlation match %d: gamma = %.3f at centre (%d,%d)\n', k, v, gx + 2, gy + 2);
  Gs(max(gx-3, 1):gx+3, max(gy-3, 1):gy+3) = -1;           % suppress this peak
end
fprintf('gamma at the flat bright square: %.3f (no correlation of shape)\n', G(2, 22));
