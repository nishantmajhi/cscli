% Course: CSC332 Image Processing
% Unit 5: Opening and closing
% Opening A o B = (A (-) B) (+) B removes small objects and thin joins;
% closing A . B = (A (+) B) (-) B fills small holes and gaps. Also shows
% idempotence and a morphological filter (opening followed by closing).
% Run: octave --no-gui --quiet ip_opening_closing.m   (or run in MATLAB)

show = @(B) disp(char('.' + B * ('#' - '.')));
% 3x3 square SE: count the 1s under the SE with conv2 (core MATLAB/Octave);
% dilation = at least one 1 (hit), erosion = all nine are 1 (fit)
dilate = @(I) conv2(double(I), ones(3), 'same') > 0;
erode  = @(I) conv2(double(I), ones(3), 'same') == 9;
opening = @(I) dilate(erode(I));
closing = @(I) erode(dilate(I));

A = false(14, 32);
A(3:12, 3:12) = true; A(4:11, 19:29) = true;     % two squares
A(7, 13:18) = true;                              % thin bridge
A(2, 16) = true; A(13, 15) = true;               % isolated noise pixels
A(6:7, 23:24) = false; A(9, 7) = false;          % small holes
disp('A: two squares, a thin bridge, noise pixels and small holes'); show(A);

O = opening(A);
fprintf('Opening (%d -> %d pixels): bridge and noise removed, holes stay\n', nnz(A), nnz(O)); show(O);
C = closing(A);
fprintf('Closing (%d -> %d pixels): holes filled, bridge stays\n', nnz(A), nnz(C)); show(C);
F = closing(opening(A));
fprintf('Opening then closing (morphological filter): %d pixels\n', nnz(F)); show(F);

fprintf('Idempotent: (A o B) o B == A o B: %d,  (A . B) . B == A . B: %d\n', ...
        isequal(opening(O), O), isequal(closing(C), C));
fprintf('Opening is a subset of A: %d; A is a subset of the closing: %d\n', ...
        all(~O(:) | A(:)), all(~A(:) | C(:)));
