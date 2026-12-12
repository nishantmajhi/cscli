% Course: CSC332 Image Processing
% Unit 2: Point operations - power-law (gamma) transformation s = c r^gamma
% gamma < 1 brightens dark images, gamma > 1 darkens washed-out images;
% includes gamma correction of a display with gamma 2.5.
% Run: octave --no-gui --quiet ip_power_law_gamma.m   (or run in MATLAB)

ramp = ' .:-=+*#%@';
art  = @(I) ramp(1 + round(9 * double(I) / 255));

[X, Y] = meshgrid(1:32, 1:12);
r = uint8(255 * (X - 1) / 31);                       % grey ramp 0..255
r(4:9, 10:22) = 40;                                  % dark object
rn = double(r) / 255;                                % normalise to [0, 1]

fprintf('Mapping table (r -> s) for several gamma values, c = 1:\n');
fprintf('   r   g=0.4  g=0.67  g=1.0  g=1.5  g=2.5\n');
for v = 0:32:255
  fprintf('%4d', v);
  fprintf(' %6d', round(255 * (v / 255) .^ [0.4 0.67 1 1.5 2.5]));
  fprintf('\n');
end
disp('Original:'); disp(art(r));
for g = [0.4 2.5]
  s = uint8(255 * rn .^ g);
  fprintf('gamma = %.1f (mean %.1f -> %.1f):\n', g, mean(r(:)), mean(double(s(:))));
  disp(art(s));
end
% Gamma correction: monitor applies r^2.5, so pre-correct with r^(1/2.5)
pre = rn .^ (1 / 2.5);
shown = pre .^ 2.5;
fprintf('After pre-correction and display, max error = %.2e\n', max(abs(shown(:) - rn(:))));
