% Course: CSC331 Wireless Networking
% Unit 4.4 and 5.5: Cell site call blocking and delay; traffic calculation
% Offered traffic A = lambda * H (Erlangs). Erlang B (blocked calls cleared)
% computed with the stable recursion B(0) = 1, B(c) = A B(c-1) / (c + A B(c-1));
% Erlang C (blocked calls delayed): probability of waiting and mean delay.
% Also checks Erlang B by simulating a cell.
% Run: octave --no-gui --quiet wn_erlang_traffic.m   (or run in MATLAB)

% The Erlang B recursion is written inline each time it is needed
calls_per_hour = 2; H = 3 / 60;               % 2 calls/hour per user, 3 min holding time
Au = calls_per_hour * H;
fprintf('Traffic per user Au = %.3f Erlang\n', Au);

fprintf('\nErlang B blocking probability\n   C    A=2     A=5     A=10    A=20\n');
for C = [5 10 15 20 30]
  fprintf('%4d', C);
  for A = [2 5 10 20]
    B = 1; for c = 1:C, B = A * B / (c + A * B); end
    fprintf(' %7.4f', B);
  end
  fprintf('\n');
end

% Channels needed for GOS = 2% and number of users supported
for C = [10 20 50]
  lo = 0; hi = C * 2;                          % bisection for A with B(A, C) = 0.02
  for it = 1:60
    A = (lo + hi) / 2; B = 1; for c = 1:C, B = A * B / (c + A * B); end
    if B > 0.02, hi = A; else, lo = A; end
  end
  fprintf('C = %2d channels, GOS 2%%: carried traffic A = %.2f E -> %d users, trunking efficiency %.1f%%\n', ...
          C, A, floor(A / Au), 100 * A * 0.98 / C);
end

% Erlang C: P(delay > 0) and mean delay for C = 10, A = 7
C = 10; A = 7;
B = 1; for c = 1:C, B = A * B / (c + A * B); end
Pc = C * B / (C - A * (1 - B));                % Erlang C from Erlang B
Dmean = Pc * H / (C - A);
fprintf('\nErlang C (C = %d, A = %d): P(wait) = %.4f, mean delay = %.2f s, P(wait > 10 s) = %.4f\n', ...
        C, A, Pc, Dmean * 3600, Pc * exp(-(C - A) * (10 / 3600) / H));

% Simulation of a cell with C = 10 channels, A = 7 Erlang (Poisson arrivals)
rand('seed', 12);
lam = A / H; T = 2000;                         % arrivals per hour, hours simulated
t = 0; busy = []; blocked = 0; total = 0;
while t < T
  t = t - log(rand) / lam; total = total + 1;
  busy = busy(busy > t);                       % release finished calls
  if numel(busy) < C, busy(end+1) = t - H * log(rand); else, blocked = blocked + 1; end %#ok<AGROW>
end
B = 1; for c = 1:C, B = A * B / (c + A * B); end
fprintf('Simulated blocking %.4f vs Erlang B %.4f (%d calls)\n', blocked / total, B, total);
