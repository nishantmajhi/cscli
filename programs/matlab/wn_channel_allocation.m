% Course: CSC331 Wireless Networking
% Unit 4.5: Channel allocation strategies - fixed (FCA) vs dynamic (DCA)
% A linear strip of 7 cells shares 70 channels with reuse distance 3 (cells
% closer than 3 apart may not use the same channel). FCA gives each cell a
% fixed set; DCA lets any cell take any channel not used within the reuse
% distance. Event-driven simulation with Poisson calls and uneven load.
% Run: octave --no-gui --quiet wn_channel_allocation.m   (or run in MATLAB)

rand('seed', 16);
nc = 7; nch = 70; reuse = 3;                     % cells on a line, channels, reuse distance
H = 1;                                           % mean holding time (normalized)
load = [12 12 12 25 12 12 12];                   % offered Erlangs per cell (hot spot in cell 4)
% FCA: channel k belongs to group mod(k, 3); cells i, i+3, i+6 reuse the same group
grp = mod(0:nch-1, reuse);
fca_set = cell(1, nc);
for i = 1:nc, fca_set{i} = find(grp == mod(i - 1, reuse)); end
fprintf('FCA: %d channels per cell (groups reused every %d cells)\n', numel(fca_set{1}), reuse);

for scheme = 1:2
  use = zeros(nc, nch);                          % use(i,k) = 1 if cell i uses channel k
  ends = zeros(0, 3);                            % rows: [end_time cell channel]
  t = 0; tot = zeros(1, nc); blk = zeros(1, nc);
  lamT = sum(load) / H;
  for ev = 1:30000
    t = t - log(rand) / lamT;                    % next arrival in the whole system
    done = ends(:, 1) <= t;                      % release finished calls
    for r = find(done)', use(ends(r, 2), ends(r, 3)) = 0; end
    ends(done, :) = [];
    i = find(rand * sum(load) < cumsum(load), 1); % which cell the call arrives in
    tot(i) = tot(i) + 1;
    if scheme == 1
      cand = fca_set{i}(use(i, fca_set{i}) == 0);
    else
      near = max(1, i - reuse + 1):min(nc, i + reuse - 1);
      cand = find(~any(use(near, :), 1));        % free within the reuse distance
    end
    if isempty(cand)
      blk(i) = blk(i) + 1;
    else
      k = cand(1); use(i, k) = 1;                % first free channel (packing)
      ends(end+1, :) = [t - H * log(rand) i k]; %#ok<AGROW>
    end
  end
  if scheme == 1, nm = 'FCA'; else, nm = 'DCA'; end
  fprintf('\n%s blocking per cell: %s\n', nm, sprintf('%.3f ', blk ./ tot));
  fprintf('%s overall blocking: %.4f\n', nm, sum(blk) / sum(tot));
end
disp('DCA borrows idle channels for the hot-spot cell, so overall blocking falls;');
disp('FCA is simpler and better when the load is uniform and heavy.');
