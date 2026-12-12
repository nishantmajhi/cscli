% Course: CSC331 Wireless Networking
% Lab 1 / Unit 1.2: Direct-sequence spread spectrum (DSSS)
% Generates a PN m-sequence with a 5-stage LFSR, spreads BPSK data bits
% (chip = bit XOR PN), passes them through noise plus a narrowband jammer,
% and despreads by correlating with the same PN code. Shows processing gain.
% Run: octave --no-gui --quiet wn_dsss_spreading.m   (or run in MATLAB)

% PN sequence: x^5 + x^3 + 1, period 2^5 - 1 = 31
reg = [1 0 0 0 0]; N = 31; pn = zeros(1, N);
for k = 1:N
  pn(k) = reg(5);
  fb = xor(reg(5), reg(3));
  reg = [fb reg(1:4)];
end
fprintf('PN sequence (31 chips): %s\n', sprintf('%d', pn));
fprintf('Balance: %d ones, %d zeros\n', nnz(pn), nnz(~pn));
c = 2 * pn - 1;                                  % bipolar chips
ac = arrayfun(@(s) sum(c .* circshift(c, [0 s])), 0:5);
fprintf('Periodic autocorrelation R(0..5): %s (N at 0, -1 elsewhere)\n', mat2str(ac));

% Spreading
rand('seed', 1); randn('seed', 1);
nbits = 200;
bits = rand(1, nbits) > 0.5;
chips = xor(repmat(pn, nbits, 1), repmat(bits', 1, N));   % each row = one spread bit
tx = 2 * double(reshape(chips', 1, [])) - 1;
fprintf('\nFirst bit %d spread to: %s\n', bits(1), sprintf('%d', chips(1, :)));

% Channel: AWGN + strong sinusoidal jammer (narrowband interference)
Ec = 1; snr_chip_db = -8;                        % very low SNR per chip
sigma = sqrt(Ec / (2 * 10^(snr_chip_db / 10)));
n = (0:numel(tx) - 1);
jam = 3 * cos(2 * pi * 0.01 * n);                % jammer power 4.5 = 6.5 dB above signal
rx = tx + sigma * randn(size(tx)) + jam;

% Despreading: multiply by the PN chips and integrate over each bit
r = reshape(rx, N, nbits)';
stat = sum(r .* repmat(c, nbits, 1), 2)';        % correlator output
dec = stat < 0;                                  % chip = bit XOR pn -> bit 1 inverts the code
fprintf('Chip SNR %.0f dB, jammer-to-signal %.1f dB\n', snr_chip_db, 10 * log10(4.5));
fprintf('Processing gain Gp = 10 log10(%d) = %.1f dB\n', N, 10 * log10(N));
fprintf('Bit errors after despreading: %d of %d (BER %.3f)\n', nnz(dec ~= bits), nbits, mean(dec ~= bits));
raw = reshape(rx > 0, N, nbits)';
fprintf('Chip errors before despreading:  %.1f%%\n', 100 * mean(mean(raw ~= chips)));
% Without spreading (one sample per bit) the same channel would give:
nb = 2 * bits - 1; rb = nb + sigma * randn(size(nb)) + 3 * cos(2 * pi * 0.31 * (0:nbits-1));
fprintf('Unspread BPSK through the same channel: BER %.3f\n', mean((rb > 0) ~= bits));
