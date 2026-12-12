% Course: CSC331 Wireless Networking
% Lab 3: QPSK detector and the relation between BER and SNR
% Gray-coded QPSK: bit pair -> (I, Q) = (+/-1, +/-1)/sqrt(2). The ML detector
% picks the nearest constellation point (sign of I and Q: the decision regions
% are the four quadrants). Simulated BER/SER are compared with theory:
% Pb = Q(sqrt(2Eb/N0)), Ps = 2Q(sqrt(Es/N0)) - Q(sqrt(Es/N0))^2.
% Run: octave --no-gui --quiet wn_qpsk_detector.m   (or run in MATLAB)

Q = @(x) 0.5 * erfc(x / sqrt(2));
const = [1+1j, -1+1j, -1-1j, 1-1j] / sqrt(2);   % Es = 1
labels = {'00', '10', '11', '01'};             % Gray code: neighbours differ in 1 bit (bit 1 -> I sign, bit 2 -> Q sign)
disp('Constellation (Gray mapping):');
for k = 1:4, fprintf('  %s -> (%+.3f, %+.3f)\n', labels{k}, real(const(k)), imag(const(k))); end

randn('seed', 4); rand('seed', 4);
Ns = 100000;
b = rand(Ns, 2) > 0.5;
sym = ((1 - 2 * b(:, 1)) + 1j * (1 - 2 * b(:, 2))) / sqrt(2);   % bit 0 -> +, bit 1 -> -
fprintf('\nEb/N0(dB)  BER(sim)   BER(theory)  SER(sim)   SER(theory)\n');
for EbN0dB = 0:2:10
  EbN0 = 10^(EbN0dB / 10); EsN0 = 2 * EbN0;       % 2 bits per symbol
  N0 = 1 / EsN0;
  r = sym + sqrt(N0 / 2) * (randn(Ns, 1) + 1j * randn(Ns, 1));
  bh = [real(r) < 0, imag(r) < 0];               % quadrant decision
  ber = mean(bh(:) ~= b(:));
  ser = mean(any(bh ~= b, 2));
  q = Q(sqrt(EsN0));
  fprintf('%6d %11.5f %11.5f %11.5f %11.5f\n', EbN0dB, ber, Q(sqrt(2 * EbN0)), ser, 2 * q - q^2);
end

% Show a few noisy received points and the detector's decision at 6 dB
N0 = 1 / (2 * 10^0.6);
r = sym(1:6) + sqrt(N0 / 2) * (randn(6, 1) + 1j * randn(6, 1));
[~, idx] = min(abs(repmat(r, 1, 4) - repmat(const, 6, 1)), [], 2);   % minimum distance
fprintf('\nReceived sample -> nearest point -> bits (sent bits)\n');
for k = 1:6
  fprintf('  (%+.2f, %+.2f) -> %d -> %s (%d%d)\n', real(r(k)), imag(r(k)), idx(k), labels{idx(k)}, b(k, :));
end
disp('QPSK has the same BER as BPSK at a given Eb/N0 but twice the bits per symbol.');
