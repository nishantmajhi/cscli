% Course: CSC331 Wireless Networking
% Lab 1: Channel coding - Hamming (7,4) block code
% Generator G = [I4 P] and parity-check H = [P' I3]; syndrome s = r H' mod 2
% identifies the single errored bit. Simulates BPSK over AWGN (hard decision)
% and compares coded and uncoded bit error rates at the same Eb/N0.
% Run: octave --no-gui --quiet wn_hamming_code.m   (or run in MATLAB)

P = [1 1 0; 0 1 1; 1 1 1; 1 0 1];
G = [eye(4) P];
H = [P' eye(3)];
disp('Generator matrix G:'); disp(G);
disp('Parity-check matrix H:'); disp(H);
fprintf('G * H'' mod 2 = 0: %d\n', ~any(any(mod(G * H', 2))));

msg = [1 0 1 1];
cw = mod(msg * G, 2);
fprintf('\nMessage %s -> codeword %s\n', mat2str(msg), mat2str(cw));
r = cw; r(3) = 1 - r(3);                         % flip bit 3
s = mod(r * H', 2);
pos = find(ismember(H', s, 'rows'));
fprintf('Received %s, syndrome %s -> error in bit %d\n', mat2str(r), mat2str(s), pos);
r(pos) = 1 - r(pos);
fprintf('Corrected %s, decoded message %s\n', mat2str(r), mat2str(r(1:4)));

% Minimum distance = smallest weight of a non-zero codeword
allmsg = dec2bin(1:15) - '0';
dmin = min(sum(mod(allmsg * G, 2), 2));
fprintf('d_min = %d -> corrects %d error, detects %d\n', dmin, floor((dmin - 1) / 2), dmin - 1);

% BER simulation: BPSK, AWGN, hard decisions, Eb/N0 per information bit
rand('seed', 2); randn('seed', 2);
nmsg = 20000;
Q = @(x) 0.5 * erfc(x / sqrt(2));
fprintf('\nEb/N0(dB)  uncoded(sim)  uncoded(theory)  Hamming(7,4)(sim)\n');
for EbN0dB = 0:2:8
  EbN0 = 10^(EbN0dB / 10);
  m = rand(nmsg, 4) > 0.5;
  % uncoded
  sig = 1 / sqrt(2 * EbN0);
  ru = (2 * m - 1) + sig * randn(size(m));
  ber_u = mean(mean((ru > 0) ~= m));
  % coded: energy per coded bit = (4/7) Eb
  c = mod(double(m) * G, 2);
  sigc = 1 / sqrt(2 * EbN0 * 4 / 7);
  rc = ((2 * c - 1) + sigc * randn(size(c))) > 0;
  S = mod(double(rc) * H', 2);
  [tf, loc] = ismember(S, H', 'rows');           % syndrome -> column of H
  for i = find(tf)', rc(i, loc(i)) = ~rc(i, loc(i)); end
  ber_c = mean(mean(rc(:, 1:4) ~= m));
  fprintf('%6d %13.5f %15.5f %16.5f\n', EbN0dB, ber_u, Q(sqrt(2 * EbN0)), ber_c);
end
disp('Coding gain appears at higher Eb/N0; at low Eb/N0 the energy split hurts.');
