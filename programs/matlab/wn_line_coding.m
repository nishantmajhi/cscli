% Course: CSC331 Wireless Networking
% Lab 1: Line coding - unipolar NRZ, polar NRZ-L, NRZ-I, polar RZ, Manchester,
% differential Manchester and AMI (bipolar) as sample arrays (4 samples per bit),
% printed as text waveforms, with the DC level of each code and decoding.
% Run: octave --no-gui --quiet wn_line_coding.m   (or run in MATLAB)

bits = [1 0 1 1 0 0 0 1 0 1];
sps = 4;                                     % samples per bit
nb = numel(bits);
up = @(v) reshape(repmat(v(:)', sps, 1), 1, []);          % hold each level for a bit
half = @(a, b) reshape([repmat(a(:)', sps / 2, 1); repmat(b(:)', sps / 2, 1)], 1, []);

codes = struct();
codes.unipolar_nrz = up(bits);
codes.polar_nrz_l  = up(2 * bits - 1);
lvl = 1; v = zeros(1, nb);                   % NRZ-I: a 1 toggles the level
for k = 1:nb, if bits(k), lvl = -lvl; end, v(k) = lvl; end
codes.nrz_i = up(v);
codes.polar_rz = half(2 * bits - 1, zeros(1, nb));
codes.manchester = half(2 * bits - 1, -(2 * bits - 1));   % 1 = high->low (G.E. Thomas; IEEE 802.3 is the reverse)
lvl = 1; first = zeros(1, nb);               % differential Manchester: 0 = transition at start
for k = 1:nb
  if bits(k) == 0, lvl = -lvl; end
  first(k) = lvl; lvl = -lvl;                % always a mid-bit transition
end
codes.diff_manchester = half(first, -first);
last = -1; v = zeros(1, nb);                 % AMI: 0 -> 0 V, 1 -> alternate +/-
for k = 1:nb, if bits(k), last = -last; v(k) = last; end, end
codes.ami = up(v);

fprintf('bits (4 samples each):\n   %s\n', sprintf('%-4d', bits));
names = fieldnames(codes);
for i = 1:numel(names)
  s = codes.(names{i});
  line = repmat(' ', 3, numel(s));
  for n = 1:numel(s), line(2 - s(n), n) = '_'; end   % +1 top row, 0 middle, -1 bottom
  fprintf('\n%-16s DC = %+.2f, transitions = %d\n', names{i}, mean(s), nnz(diff(s)));
  for r = 1:3, fprintf('   %s\n', line(r, :)); end
end

% Decoding
rx = codes.manchester;
dec_m = rx(1:sps:end) > 0;                   % first half carries the bit (as encoded)
rx = codes.ami; dec_a = abs(rx(1:sps:end)) > 0;
rx = codes.nrz_i; lv = rx(1:sps:end); dec_i = abs(diff([1 lv])) > 0;
fprintf('\nDecoded Manchester OK: %d, AMI OK: %d, NRZ-I OK: %d\n', ...
        isequal(dec_m, logical(bits)), isequal(dec_a, logical(bits)), isequal(dec_i, logical(bits)));
disp('Polar/Manchester/AMI have little DC; Manchester is self-clocking (a transition every bit).');
