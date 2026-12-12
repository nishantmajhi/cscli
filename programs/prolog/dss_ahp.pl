% Course: CSC483 Decision Support System and Expert System
% Unit 3: Model-driven DSS - Analytic Hierarchy Process (AHP)
% Pairwise comparison matrices (Saaty 1-9 scale) give criterion weights and
% alternative scores via the principal eigenvector (power iteration). The
% consistency ratio CR = CI / RI checks the judgements (CR < 0.10 is OK).
% Example: choosing a site for a new branch office.
% Run: swipl -q -g main -t halt dss_ahp.pl

criteria([cost, accessibility, market_size]).
alternatives([kathmandu, pokhara, butwal]).

% criteria comparison: row i vs column j
matrix(criteria, [[1,   1/3, 1/2],
                  [3,   1,   2  ],
                  [2,   1/2, 1  ]]).
% alternatives compared under each criterion
matrix(cost,          [[1, 1/5, 1/3], [5, 1, 3], [3, 1/3, 1]]).   % cheaper is better
matrix(accessibility, [[1, 3, 5], [1/3, 1, 3], [1/5, 1/3, 1]]).
matrix(market_size,   [[1, 4, 7], [1/4, 1, 3], [1/7, 1/3, 1]]).

random_index(3, 0.58). random_index(4, 0.90). random_index(5, 1.12).

mat_vec(M, V, R) :- maplist([Row, X]>>foldl([A, B, S0, S]>>(S is S0 + A * B), Row, V, 0, X), M, R).
normalise(V, N) :- sum_list(V, S), maplist([X, Y]>>(Y is X / S), V, N).

% Power iteration for the principal eigenvector
priority(M, W, LambdaMax) :-
    length(M, N), findall(1, between(1, N, _), V0),
    iterate(M, V0, 50, W),
    mat_vec(M, W, MW),
    maplist([A, B, C]>>(C is A / B), MW, W, Ratios),
    sum_list(Ratios, S), LambdaMax is S / N.
iterate(_, V, 0, V) :- !.
iterate(M, V, K, W) :- mat_vec(M, V, V1), normalise(V1, V2), K1 is K - 1, iterate(M, V2, K1, W).

consistency(M, CR) :-
    priority(M, _, L), length(M, N), random_index(N, RI),
    CI is (L - N) / (N - 1), CR is CI / RI.

show_vec(Names, V) :- forall(nth1(I, Names, Nm), ( nth1(I, V, X), format("    ~w~t~20|~3f~n", [Nm, X]) )).

main :-
    criteria(Cs), alternatives(As),
    matrix(criteria, MC), priority(MC, WC, _), consistency(MC, CRc),
    format("Criterion weights (CR = ~3f):~n", [CRc]), show_vec(Cs, WC),
    findall(W, ( member(C, Cs), matrix(C, M), priority(M, W, _), consistency(M, CR),
                 format("Scores under ~w (CR = ~3f):~n", [C, CR]), show_vec(As, W) ), Ws),
    % overall score = sum over criteria of weight x score
    length(As, NA), numlist(1, NA, Is),
    findall(T-A, ( member(I, Is), nth1(I, As, A),
                   foldl([Wc, Wa, S0, S]>>( nth1(I, Wa, X), S is S0 + Wc * X ), WC, Ws, 0, T) ), Tot),
    sort(0, @>=, Tot, Ranked),
    writeln('Overall priorities:'),
    forall(member(T-A, Ranked), format("    ~w~t~20|~3f~n", [A, T])),
    Ranked = [_-Best|_], format("Best site: ~w~n", [Best]).
