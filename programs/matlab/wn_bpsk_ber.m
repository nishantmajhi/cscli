% Course: CSC331 Wireless Networking
% Unit 3.1: Digital modulation - BPSK over AWGN, BER versus Eb/N0
% Monte Carlo simulation of antipodal signalling s = +/-sqrt(Eb) with a
% matched-filter (sign) detector, compared with theory Pb = Q(sqrt(2 Eb/N0)).
% Run: octave --no-gui --quiet wn_bpsk_ber.m   (or run in MATLAB)

Q = @(x) 0.5 * erfc(x / sqrt(2));
randn('seed', 3); rand('seed', 3);
N = 200000;
bits = rand(1, N) > 0.5;
s = 2 * bits - 1;                               % Eb = 1
fprintf('Eb/N0(dB)   errors      BER(sim)     BER(theory)\n');
for EbN0dB = 0:1:9
  N0 = 1 / 10^(EbN0dB / 10);
  r = s + sqrt(N0 / 2) * randn(1, N);          % noise variance N0/2 per dimension
  dec = r > 0;                                  % decision threshold at 0
  e = nnz(dec ~= bits);
  fprintf('%6d %10d %14.6f %14.6f\n', EbN0dB, e, e / N, Q(sqrt(2 / N0)));
end
fprintf('\nEb/N0 needed for BER = 1e-5 (theory): ');
x = 0:0.01:12; [~, i] = min(abs(Q(sqrt(2 * 10.^(x / 10))) - 1e-5));
fprintf('%.2f dB\n', x(i));
disp('(Simulated BER below ~1e-5 needs more bits than used here.)');
