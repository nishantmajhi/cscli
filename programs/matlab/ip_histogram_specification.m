% Course: CSC332 Image Processing
% Unit 2: Histogram matching (specification)
% Equalize the input (T), equalize the desired histogram (G), then map each
% level r to z = G^-1(T(r)) by choosing the smallest z with G(z) >= T(r).
% Run: octave --no-gui --quiet ip_histogram_specification.m   (or run in MATLAB)

% 3-bit example: input histogram and the specified (desired) histogram
L = 8;
pr = [0.19 0.25 0.21 0.16 0.08 0.06 0.03 0.02];
pz = [0.00 0.00 0.00 0.15 0.20 0.30 0.20 0.15];
T = round((L - 1) * cumsum(pr));       % s = T(r)
G = round((L - 1) * cumsum(pz));       % v = G(z)
map = zeros(1, L);
for r = 1:L
  map(r) = find(G >= T(r), 1) - 1;     % inverse mapping z = G^-1(s)
end
fprintf(' r  T(r)  z     z  G(z)\n');
for k = 1:L
  fprintf('%2d  %3d  %2d    %2d  %3d\n', k - 1, T(k), map(k), k - 1, G(k));
end
pout = accumarray(map' + 1, pr', [L 1])';
fprintf('Resulting histogram:'); fprintf(' %.2f', pout); fprintf('\n');
fprintf('Specified histogram:'); fprintf(' %.2f', pz); fprintf('\n');
