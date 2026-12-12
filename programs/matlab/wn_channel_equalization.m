% Course: CSC331 Wireless Networking
% Unit 3.2.4: Channel equalization - zero-forcing (ZF) and adaptive LMS
% A 3-tap ISI channel distorts BPSK symbols. A linear transversal equalizer
% is designed by ZF (forces the combined response to a delta) and trained
% adaptively by LMS: w <- w + mu e x. Compares BER before/after.
% Run: octave --no-gui --quiet wn_channel_equalization.m   (or run in MATLAB)

rand('seed', 10); randn('seed', 10);
hc = [0.3 1 0.4];                             % channel impulse response (ISI)
Ntap = 11; delay = 6;                         % equalizer length and decision delay
N = 20000;
s = 2 * (rand(1, N) > 0.5) - 1;
snr_db = 15; sigma = sqrt(sum(hc.^2) / 10^(snr_db / 10));   % noise sd for this SNR
x = conv(s, hc); x = x(1:N) + sigma * randn(1, N);
dec_raw = x(2:N) > 0;                          % channel delay 1 (main tap is second)
fprintf('Channel h = %s, SNR %d dB\n', mat2str(hc), snr_db);
fprintf('No equalizer: BER %.4f\n', mean(dec_raw ~= (s(1:N-1) > 0)));

% Zero-forcing: solve the convolution matrix for a delayed delta (least squares)
Hm = zeros(Ntap + numel(hc) - 1, Ntap);
for k = 1:Ntap, Hm(k:k + numel(hc) - 1, k) = hc'; end
dvec = zeros(size(Hm, 1), 1); dvec(delay + 1) = 1;
wzf = Hm \ dvec;
comb = conv(hc, wzf');
fprintf('\nZF equalizer taps: %s\n', mat2str(round(wzf' * 1000) / 1000));
fprintf('Combined response (should be ~delta at %d): %s\n', delay + 1, mat2str(round(comb * 100) / 100));
y = filter(wzf, 1, x);
fprintf('ZF equalized BER: %.4f\n', mean((y(delay + 1:N) > 0) ~= (s(1:N - delay) > 0)));

% LMS adaptive equalizer with a training sequence
w = zeros(Ntap, 1); mu = 0.01; buf = zeros(Ntap, 1);
ntrain = 2000; mse = zeros(1, N);
for n = 1:N
  buf = [x(n); buf(1:end-1)];
  yn = w' * buf;
  if n > delay
    if n <= ntrain, d = s(n - delay); else, d = sign(yn); end   % training then decision-directed
    e = d - yn; mse(n) = e^2;
    w = w + mu * e * buf;
  end
end
fprintf('\nLMS: MSE over first 200 symbols %.3f, symbols 1800-2000 %.4f\n', ...
        mean(mse(delay + 1:200)), mean(mse(1800:2000)));
fprintf('LMS taps after convergence: %s\n', mat2str(round(w' * 1000) / 1000));
y = filter(w, 1, x);
fprintf('LMS equalized BER (after training): %.4f\n', ...
        mean((y(ntrain:N) > 0) ~= (s(ntrain - delay:N - delay) > 0)));
