% Course: CSC331 Wireless Networking
% Unit 7.2.1: Multicarrier modulation - basic OFDM transmitter and receiver
% QPSK symbols on 64 subcarriers -> IFFT -> cyclic prefix -> multipath
% channel + AWGN -> remove CP -> FFT -> one-tap equalizer per subcarrier.
% Shows that a CP longer than the channel removes ISI, and what happens without it.
% Run: octave --no-gui --quiet wn_ofdm_system.m   (or run in MATLAB)

rand('seed', 11); randn('seed', 11);
Nfft = 64; Ncp = 16; Nsym = 500;
h = [0.8 0 0.5 0 0 0.3 0.1];                   % multipath channel, 7 taps < Ncp
h = h / norm(h);
H = fft(h, Nfft).';                             % channel frequency response
fprintf('Nfft = %d, CP = %d samples, channel length %d, |H(k)| range %.2f..%.2f\n', ...
        Nfft, Ncp, numel(h), min(abs(H)), max(abs(H)));

bits = rand(2 * Nfft, Nsym) > 0.5;
X = ((1 - 2 * bits(1:2:end, :)) + 1j * (1 - 2 * bits(2:2:end, :))) / sqrt(2);   % QPSK
x = ifft(X) * sqrt(Nfft);                        % time-domain OFDM symbols (unit power)
papr = max(abs(x).^2) ./ mean(abs(x).^2);
fprintf('Mean PAPR of an OFDM symbol: %.2f dB (max %.2f dB)\n', ...
        10 * log10(mean(papr)), 10 * log10(max(papr)));

for useCP = [1 0]
  cp = Ncp * useCP;
  tx = [x(end - cp + 1:end, :); x];             % add cyclic prefix
  txs = tx(:).';
  if useCP, label = 'With'; else, label = 'No'; end
  fprintf('\n%s cyclic prefix (efficiency %.1f%%):\n', label, 100 * Nfft / (Nfft + cp));
  for snr = [5 10 20]
    rx = filter(h, 1, txs);
    rx = rx + sqrt(10^(-snr / 10) / 2) * (randn(size(rx)) + 1j * randn(size(rx)));
    R = reshape(rx, Nfft + cp, Nsym);
    Y = fft(R(cp + 1:end, :)) / sqrt(Nfft);      % remove CP, FFT
    Xh = Y ./ repmat(H, 1, Nsym);                % one-tap (zero-forcing) equalizer
    bh = false(size(bits));
    bh(1:2:end, :) = real(Xh) < 0; bh(2:2:end, :) = imag(Xh) < 0;
    fprintf('  SNR %2d dB: BER %.5f\n', snr, mean(bh(:) ~= bits(:)));
  end
end
disp('Without the CP, the previous symbol leaks in (ISI/ICI) and an error floor remains.');
