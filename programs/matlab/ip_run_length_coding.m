% Course: CSC332 Image Processing
% Unit 4: Image compression - pixel coding: run-length coding (RLE)
% Encodes each row of a binary image as alternating run lengths (starting
% with a white run, possibly 0), and a grey image as (value, count) pairs;
% decodes and reports the compression ratio.
% Run: octave --no-gui --quiet ip_run_length_coding.m   (or run in MATLAB)

B = zeros(12, 40);
B(3:10, 5:14) = 1; B(4:9, 22:35) = 1; B(6:7, 8:11) = 0;   % binary document-like image
for r = 1:size(B, 1), fprintf('%s\n', char('.' + B(r, :) * ('#' - '.'))); end

% Binary RLE: runs alternate 0,1,0,... starting with a 0-run
codes = cell(size(B, 1), 1); total = 0;
for r = 1:size(B, 1)
  row = B(r, :); runs = []; cur = 0; cnt = 0;
  for p = row
    if p == cur, cnt = cnt + 1;
    else, runs(end+1) = cnt; cur = p; cnt = 1; end %#ok<AGROW>
  end
  runs(end+1) = cnt; codes{r} = runs; total = total + numel(runs); %#ok<AGROW>
end
fprintf('\nRow 6 runs (0-run first): %s\n', mat2str(codes{6}));
% Decode
D = zeros(size(B));
for r = 1:size(B, 1)
  v = 0; c = 1;
  for L = codes{r}
    D(r, c:c+L-1) = v; c = c + L; v = 1 - v;
  end
end
bitsrun = ceil(log2(size(B, 2) + 1));
fprintf('Decoded equals original: %d\n', isequal(D, B));
fprintf('Original %d bits, RLE %d runs x %d bits = %d bits, ratio %.2f:1\n', ...
        numel(B), total, bitsrun, total * bitsrun, numel(B) / (total * bitsrun));

% Grey-level RLE as (value, count) pairs on a scan line
line = [12 12 12 12 50 50 50 50 50 50 200 200 12 12 12 12 12];
vals = line([true diff(line) ~= 0]);
cnts = diff([find([true diff(line) ~= 0]) numel(line) + 1]);
fprintf('\nScan line: %s\n(value,count): ', mat2str(line));
fprintf('(%d,%d) ', [vals; cnts]); fprintf('\n');
fprintf('Decoded OK: %d, %d values -> %d pairs\n', isequal(repelem(vals, cnts), line), ...
        numel(line), numel(vals));
