% Course: CSC331 Wireless Networking
% Lab 1: Channel coding - rate 1/2 convolutional encoder (K = 3, generators
% 7 and 5 octal) and hard-decision Viterbi decoder (4-state trellis, Hamming
% branch metrics, survivor paths). Corrects scattered channel bit errors.
% Run: octave --no-gui --quiet wn_convolutional_viterbi.m   (or run in MATLAB)

g1 = [1 1 1]; g2 = [1 0 1];                   % 7 and 5 in octal
msg = [1 0 1 1 0 0 1 0];
u = [msg 0 0];                                % two tail bits flush the encoder to state 0
% Encoder: state = previous two input bits [s1 s2]
s = [0 0]; code = zeros(1, 2 * numel(u));
for k = 1:numel(u)
  reg = [u(k) s];
  code(2*k-1) = mod(sum(reg .* g1), 2);
  code(2*k)   = mod(sum(reg .* g2), 2);
  s = [u(k) s(1)];
end
fprintf('Message:  %s\n', sprintf('%d', msg));
fprintf('Codeword: %s\n', sprintf('%d%d ', reshape(code, 2, [])));

% Channel: flip three well separated bits
rx = code; err = [3 10 17]; rx(err) = 1 - rx(err);
fprintf('Received: %s  (errors at bits %s)\n', sprintf('%d%d ', reshape(rx, 2, [])), mat2str(err));

% Trellis tables: next state and output for state (0..3) and input (0/1)
nxt = zeros(4, 2); out = zeros(4, 2, 2);
for st = 0:3
  s1 = floor(st / 2); s2 = mod(st, 2);
  for b = 0:1
    reg = [b s1 s2];
    nxt(st+1, b+1) = b * 2 + s1;
    out(st+1, b+1, :) = [mod(sum(reg .* g1), 2) mod(sum(reg .* g2), 2)];
  end
end
% Viterbi
L = numel(u);
pm = [0 inf inf inf];                          % path metrics, start in state 0
prev = zeros(4, L); inbit = zeros(4, L);
for k = 1:L
  r = rx(2*k-1:2*k);
  npm = inf(1, 4);
  for st = 1:4
    if isinf(pm(st)), continue; end
    for b = 0:1
      ns = nxt(st, b+1) + 1;
      bm = sum(r ~= squeeze(out(st, b+1, :))');  % Hamming distance branch metric
      if pm(st) + bm < npm(ns)                  % add-compare-select
        npm(ns) = pm(st) + bm; prev(ns, k) = st; inbit(ns, k) = b;
      end
    end
  end
  pm = npm;
end
st = 1; dec = zeros(1, L);                     % trace back from state 0
for k = L:-1:1
  dec(k) = inbit(st, k); st = prev(st, k);
end
fprintf('Final path metric (number of corrected bit errors): %d\n', pm(1));
fprintf('Decoded:  %s  -> correct: %d\n', sprintf('%d', dec(1:numel(msg))), isequal(dec(1:numel(msg)), msg));
fprintf('Free distance of this code is 5: up to 2 errors in a constraint span are corrected.\n');
