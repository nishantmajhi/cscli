% Course: CSC331 Wireless Networking
% Unit 5.2: Call admission control - guard channel scheme
% A cell has C channels; g of them are reserved for handoff calls. New calls
% are admitted only when fewer than C - g channels are busy. Solves the
% birth-death Markov chain for new-call blocking Pb and handoff dropping Pd.
% Run: octave --no-gui --quiet wn_call_admission_control.m   (or run in MATLAB)

C = 20; mu = 1 / 3;                             % channels, service rate (1/min)
lam_n = 4.5; lam_h = 1.5;                       % new and handoff call rates (per min)
fprintf('C = %d channels, new calls %.1f/min, handoff calls %.1f/min, mean hold %.0f min\n', ...
        C, lam_n, lam_h, 1 / mu);
fprintf('Offered load = %.1f Erlang\n\n', (lam_n + lam_h) / mu);
fprintf('  guard g   P(new blocked)   P(handoff dropped)   utilization\n');
for g = 0:4
  p = zeros(1, C + 1); p(1) = 1;                % unnormalized state probabilities
  for k = 1:C
    lam = lam_n + lam_h;                        % arrival rate in state k-1
    if k - 1 >= C - g, lam = lam_h; end         % only handoffs admitted in guard region
    p(k + 1) = p(k) * lam / (k * mu);           % balance: p(k) lam = p(k+1) (k+1) mu
  end
  p = p / sum(p);
  Pb = sum(p(C - g + 1:end));                   % new call blocked if k >= C - g
  Pd = p(end);                                  % handoff dropped only if all C busy
  util = sum((0:C) .* p) / C;
  fprintf('%7d %15.4f %18.5f %14.3f\n', g, Pb, Pd, util);
end
disp('Reserving a few channels cuts handoff dropping (worse for users than blocking)');
disp('at the cost of slightly more new-call blocking.');

% Check one case by simulation (g = 2)
rand('seed', 18); g = 2;
busy = 0; t = 0; tot = [0 0]; rej = [0 0]; lamT = lam_n + lam_h;
for ev = 1:300000
  rate = lamT + busy * mu;
  t = t - log(rand) / rate;
  if rand < busy * mu / rate
    busy = busy - 1;                            % a call ends
  else
    isH = rand < lam_h / lamT; ty = 1 + isH;
    tot(ty) = tot(ty) + 1;
    if busy < C - g || (isH && busy < C), busy = busy + 1; else, rej(ty) = rej(ty) + 1; end
  end
end
fprintf('\nSimulation g = 2: new-call blocking %.4f, handoff dropping %.5f\n', rej(1) / tot(1), rej(2) / tot(2));
