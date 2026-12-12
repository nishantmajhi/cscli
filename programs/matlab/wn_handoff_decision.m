% Course: CSC331 Wireless Networking
% Unit 5.3: Handoff management - received signal strength based handoff
% A mobile drives from BS A (at 0 m) to BS B (at 2000 m). Received power
% follows log-distance path loss plus correlated shadowing. Compares the
% number of handoffs (ping-pong) and handoff location for decisions using
% (1) the strongest signal, (2) a hysteresis margin, (3) hysteresis plus a
% threshold on the serving signal.
% Run: octave --no-gui --quiet wn_handoff_decision.m   (or run in MATLAB)

randn('seed', 17);
x = 10:10:1990;                                 % positions every 10 m
Pt = 40; n = 3.5; sigma = 6; dcorr = 50;        % dBm, exponent, shadowing dB, decorrelation m
pl = @(d) 30 + 10 * n * log10(d);               % path loss in dB (d in m)
% correlated shadowing (first-order autoregressive along the route)
rho = exp(-10 / dcorr);
sA = zeros(size(x)); sB = sA; sA(1) = sigma * randn; sB(1) = sigma * randn;
for k = 2:numel(x)
  sA(k) = rho * sA(k-1) + sqrt(1 - rho^2) * sigma * randn;
  sB(k) = rho * sB(k-1) + sqrt(1 - rho^2) * sigma * randn;
end
PA = Pt - pl(x) + sA; PB = Pt - pl(2000 - x) + sB;

rules = {'strongest BS', 'hysteresis 6 dB', 'hysteresis 6 dB + threshold -100 dBm'};
for r = 1:3
  serving = 1; nho = 0; where = [];
  for k = 1:numel(x)
    if serving == 1, cur = PA(k); other = PB(k); else, cur = PB(k); other = PA(k); end
    switch r
      case 1, go = other > cur;
      case 2, go = other > cur + 6;
      case 3, go = other > cur + 6 && cur < -100;
    end
    if go
      serving = 3 - serving; nho = nho + 1; where(end+1) = x(k); %#ok<AGROW>
    end
  end
  fprintf('%-38s handoffs: %2d  at x = %s m\n', rules{r}, nho, mat2str(where));
end
mid = find(abs(x - 1000) < 1);
fprintf('\nAt the midpoint: P_A = %.1f dBm, P_B = %.1f dBm\n', PA(mid), PB(mid));
fprintf('Hysteresis prevents ping-pong; a threshold delays handoff until it is needed,\n');
fprintf('but too low a threshold risks dropping the call before handoff completes.\n');
% Handoff margin Delta = Pr_handoff - Pr_min and the time available
v = 20; slope = 10 * n / log(10) / 1000;        % dB per metre near 1000 m (approx)
fprintf('Margin 6 dB at %d m/s with a %.3f dB/m fall-off gives about %.1f s to complete handoff.\n', ...
        v, slope, 6 / slope / v);
