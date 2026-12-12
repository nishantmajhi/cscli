% Course: CSC331 Wireless Networking
% Unit 5.4: Location management for cellular and PCS networks
% Trade-off between location update (registration) cost and paging cost as
% the location area (LA) grows, using the fluid-flow mobility model:
% LA boundary crossing rate = v L / (pi S) for an LA of perimeter L, area S.
% Also simulates a random-walk user to count LA crossings.
% Run: octave --no-gui --quiet wn_location_management.m   (or run in MATLAB)

R = 1;                                          % cell radius (km), hexagonal cells
Acell = 3 * sqrt(3) / 2 * R^2;
v = 30;                                         % mean speed km/h
lam_call = 2;                                   % incoming calls per hour
Cu = 10; Cp = 1;                                % cost of one update, of paging one cell
fprintf('Cells per LA  updates/h  paging cells/h  total cost/h\n');
best = inf;
for K = [1 3 7 19 37 61]                        % hexagonal rings: 1, 7, 19, ... (and 3, 37, 61)
  S = K * Acell;                                % LA area
  L = 2 * sqrt(pi * S) * 1.1;                   % perimeter (roughly circular, 10% ragged)
  upd = v * L / (pi * S);                       % fluid-flow crossing rate (per hour)
  page = lam_call * K;                          % every cell in the LA is paged per call
  cost = Cu * upd + Cp * page;
  fprintf('%9d %11.2f %14.1f %14.2f\n', K, upd, page, cost);
  if cost < best, best = cost; Kbest = K; end
end
fprintf('Lowest total cost with %d cells per location area\n', Kbest);

% Random-walk check: user on a grid of square cells (side 1.6 km), LA = 3x3 cells
rand('seed', 19);
side = 1.6; la = 3; T = 2000; step = v / 60;     % one step per minute
pos = [0.8 0.8]; laIdx = floor(pos / (side * la)); crossings = 0;
for m = 1:T * 60 / 60
  th = 2 * pi * rand; pos = pos + step * [cos(th) sin(th)];
  newIdx = floor(pos / (side * la));
  if any(newIdx ~= laIdx), crossings = crossings + 1; laIdx = newIdx; end
end
fprintf('\nRandom walk (speed %d km/h, %d min): %d LA crossings = %d location updates\n', ...
        v, T, crossings, crossings);
fprintf('Paging per call with LA = %dx%d cells: %d cells (blanket paging)\n', la, la, la^2);
disp('Larger LAs mean fewer updates but more cells to page for each incoming call.');
