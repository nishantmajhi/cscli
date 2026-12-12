% Course: CSC331 Wireless Networking
% Unit 3.3: Multiple access - code division (CDMA) with orthogonal Walsh codes
% Builds Walsh codes from the Hadamard matrix, lets 4 users transmit at the
% same time and frequency, and recovers each user's bits by correlating the
% summed signal with that user's code (cross-correlation = 0).
% Run: octave --no-gui --quiet wn_cdma_walsh_codes.m   (or run in MATLAB)

Hm = 1;
while size(Hm, 1) < 8, Hm = [Hm Hm; Hm -Hm]; end
W = Hm(2:5, :);                               % 4 users, length-8 codes (row 1 = all ones skipped)
disp('Walsh codes of the 4 users (+1/-1):'); disp(W);
disp('Cross-correlation matrix W*W'' (8 on the diagonal, 0 elsewhere):'); disp(W * W');

data = [1 0 1; 0 0 1; 1 1 0; 0 1 1];          % 3 bits for each of 4 users
d = 2 * data - 1;
tx = zeros(1, 3 * 8);
for u = 1:4
  chips = kron(d(u, :), W(u, :));             % spread: each bit times the code
  tx = tx + chips;                            % signals add in the air
end
fprintf('Composite channel signal (chips): %s\n', mat2str(tx));
randn('seed', 13);
rx = tx + 0.5 * randn(size(tx));             % add noise
for u = 1:4
  corr = reshape(rx, 8, 3)' * W(u, :)' / 8;   % despread each bit period
  fprintf('User %d: correlator outputs %s -> bits %s (sent %s)\n', u, ...
          mat2str(round(corr' * 100) / 100), mat2str(double(corr' > 0)), mat2str(data(u, :)));
end

% Near-far problem with non-orthogonal (random) codes and unequal powers
rand('seed', 13);
C = 2 * (rand(2, 31) > 0.5) - 1;
fprintf('\nRandom 31-chip codes: normalized cross-correlation %.3f\n', C(1, :) * C(2, :)' / 31);
for P2 = [1 10 100]
  r = 1 * C(1, :) + sqrt(P2) * (-1) * C(2, :);     % user 1 sends +1, user 2 sends -1
  fprintf('User 2 power %3dx user 1: user 1 correlator = %+.3f\n', P2, r * C(1, :)' / 31);
end
disp('Power control is needed in CDMA when codes are not perfectly orthogonal.');
