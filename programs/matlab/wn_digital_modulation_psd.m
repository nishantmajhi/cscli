% Course: CSC331 Wireless Networking
% Unit 3.1: Bandpass transmission - ASK, FSK and PSK waveforms and their
% power spectral density (periodogram via the FFT). Shows the carrier
% components, main-lobe width (2/Tb for ASK/PSK) and FSK's two tones.
% Run: octave --no-gui --quiet wn_digital_modulation_psd.m   (or run in MATLAB)

rand('seed', 5);
fs = 1000; Tb = 0.1; spb = fs * Tb;           % 100 samples per bit, Rb = 10 bit/s
fc = 100; f1 = 80; f2 = 120;
nb = 256; bits = rand(1, nb) > 0.5;
b = reshape(repmat(bits, spb, 1), 1, []);
t = (0:numel(b) - 1) / fs;
ask = b .* cos(2 * pi * fc * t);                         % on-off keying
psk = (2 * b - 1) .* cos(2 * pi * fc * t);               % BPSK
ph = 2 * pi * cumsum(f1 + (f2 - f1) * b) / fs;           % continuous-phase FSK
fsk = cos(ph);

fprintf('First 4 bits %s; samples of BPSK at the start of each bit: %s\n', ...
        mat2str(double(bits(1:4))), mat2str(round(psk(1:spb:4 * spb) * 100) / 100));
names = {'ASK', 'BPSK', 'FSK'}; sigs = {ask, psk, fsk};
f = (0:numel(b) / 2 - 1) * fs / numel(b);
for k = 1:3
  x = sigs{k};
  X = abs(fft(x)).^2 / (fs * numel(x));                 % periodogram
  Pxx = X(1:numel(f)); Pxx(2:end) = 2 * Pxx(2:end);
  Ptot = sum(Pxx) * (f(2) - f(1));
  [~, ipk] = max(Pxx);
  band = f >= fc - 1 / Tb & f <= fc + 1 / Tb;
  fprintf('\n%s: average power %.3f, PSD peak at %.1f Hz\n', names{k}, Ptot, f(ipk));
  if k < 3
    fprintf('  power within the main lobe fc +/- 1/Tb (%d..%d Hz): %.1f%%\n', ...
            fc - 1 / Tb, fc + 1 / Tb, 100 * sum(Pxx(band)) / sum(Pxx));
  else
    near = @(fr) sum(Pxx(abs(f - fr) < 3)) / sum(Pxx);
    fprintf('  power near f1 = %d Hz: %.1f%%, near f2 = %d Hz: %.1f%%\n', f1, 100 * near(f1), f2, 100 * near(f2));
  end
  % coarse text PSD between 50 and 150 Hz (dB relative to peak)
  edges = 50:5:150; line = '';
  for e = 1:numel(edges) - 1
    p = max(Pxx(f >= edges(e) & f < edges(e+1)));
    lev = max(0, min(9, round(9 + 10 * log10(p / max(Pxx)) / 4)));
    line = [line char('0' + lev)]; %#ok<AGROW>
  end
  fprintf('  PSD 50..150 Hz in 5 Hz bins (9 = peak, -4 dB per step): %s\n', line);
end
fprintf('\nASK puts half its power in a discrete carrier line; BPSK has no carrier line.\n');
