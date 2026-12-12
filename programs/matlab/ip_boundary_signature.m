% Course: CSC332 Image Processing
% Unit 7: Boundary descriptors - signatures r(theta)
% A signature is a 1-D function of the boundary: distance from the centroid
% versus angle. A circle gives a constant, a square gives four peaks; the
% signature normalized by its maximum is scale invariant.
% Run: octave --no-gui --quiet ip_boundary_signature.m   (or run in MATLAB)

thetas = 0:15:345;
shapes = {'circle r=10', 'square side 20', 'square side 40', 'triangle'};
for s = 1:numel(shapes)
  r = zeros(size(thetas));
  for k = 1:numel(thetas)
    t = thetas(k);
    switch s
      case 1, r(k) = 10;
      case 2, r(k) = 10 / max(abs(cosd(t)), abs(sind(t)));     % ray hits the square
      case 3, r(k) = 20 / max(abs(cosd(t)), abs(sind(t)));
      case 4  % equilateral triangle with inradius 5: r = 5 / cos(angle to nearest side normal)
        a = mod(t - 90, 120) - 60; r(k) = 5 / cosd(a);
    end
  end
  rn = r / max(r);
  fprintf('\n%s: mean r = %.2f, min %.2f, max %.2f, number of peaks %d\n', shapes{s}, ...
          mean(r), min(r), max(r), nnz(rn > circshift(rn, [0 1]) & rn >= circshift(rn, [0 -1]) & rn > 0.999 * max(rn)));
  fprintf('  normalized r(theta): %s\n', sprintf('%.2f ', rn));
  % text plot of the signature
  for lev = 1:-0.25:0.5
    fprintf('  %4.2f |%s\n', lev, char(' ' + (rn >= lev - 0.125) * ('*' - ' ')));
  end
end
fprintf('\nSquares of side 20 and 40 have identical normalized signatures (scale invariance).\n');
