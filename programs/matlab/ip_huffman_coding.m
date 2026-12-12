% Course: CSC332 Image Processing
% Unit 4: Image compression models - coding redundancy and Huffman coding
% Builds a Huffman code for the grey levels of a small image by repeatedly
% merging the two least probable nodes, then compares average code length
% with the entropy and fixed-length coding (compression ratio, redundancy).
% Run: octave --no-gui --quiet ip_huffman_coding.m   (or run in MATLAB)

% 4x8 image with 6 grey levels (skewed histogram -> coding redundancy)
f = [21 21 21 95 169 243 243 243;
     21 21 21 95 169 243 243 243;
     21 21 21 95 169 243 243 243;
     21 21 21 95 169 243 243 243] ;
f(2, 4) = 130; f(3, 5) = 60;
levels = unique(f(:))';
p = arrayfun(@(v) mean(f(:) == v), levels);

% Huffman tree: nodes hold symbol lists; prepend 0/1 to codes when merging
codes = repmat({''}, 1, numel(levels));
groups = num2cell(1:numel(levels)); prob = p;
while numel(prob) > 1
  [prob, ord] = sort(prob); groups = groups(ord);
  for s = groups{1}, codes{s} = ['0' codes{s}]; end
  for s = groups{2}, codes{s} = ['1' codes{s}]; end
  groups = [{[groups{1} groups{2}]} groups(3:end)];
  prob = [prob(1) + prob(2) prob(3:end)];
end

fprintf('level   p(r)   code\n');
for k = 1:numel(levels)
  fprintf('%5d  %.4f  %s\n', levels(k), p(k), codes{k});
end
Lavg = sum(p .* cellfun(@numel, codes));
H = -sum(p .* log2(p));
Lfix = ceil(log2(numel(levels)));
fprintf('Entropy H = %.4f bits/pixel\n', H);
fprintf('Huffman average length = %.4f bits/pixel (efficiency %.2f%%)\n', Lavg, 100 * H / Lavg);
fprintf('Fixed-length code = %d bits; natural 8-bit code = 8 bits\n', Lfix);
fprintf('Compression ratio vs 8 bits C = %.2f, relative redundancy R = 1 - 1/C = %.3f\n', ...
        8 / Lavg, 1 - Lavg / 8);

% Encode and decode the image (prefix code: read bits until a codeword matches)
bits = [codes{arrayfun(@(v) find(levels == v), f(:)')}];
fprintf('Encoded image: %d bits instead of %d\n', numel(bits), 8 * numel(f));
dec = zeros(1, numel(f)); k = 1; cur = '';
for b = bits
  cur = [cur b]; %#ok<AGROW>
  hit = find(strcmp(codes, cur));
  if ~isempty(hit), dec(k) = levels(hit); k = k + 1; cur = ''; end
end
fprintf('Decoded image equals original: %d\n', isequal(reshape(dec, size(f)), f));
