% Course: CSC483 Decision Support System and Expert System
% Unit 3: Building Model-driven DSS - multi-criteria weighted scoring
% Choose an ERP vendor by the weighted-sum model: normalise each criterion
% (benefit criteria up, cost criteria down) to 0..1, multiply by weights,
% rank the alternatives, and run a what-if sensitivity check on a weight.
% Run: swipl -q -g main -t halt dss_weighted_scoring.pl

% criterion(Name, Weight, benefit | cost)
criterion(cost,        0.30, cost).
criterion(features,    0.25, benefit).
criterion(support,     0.20, benefit).
criterion(ease_of_use, 0.15, benefit).
criterion(delivery,    0.10, cost).      % months to deploy

% score(Alternative, Criterion, RawValue)
score(vendor_a, cost, 45). score(vendor_a, features, 8). score(vendor_a, support, 7).
score(vendor_a, ease_of_use, 6). score(vendor_a, delivery, 6).
score(vendor_b, cost, 30). score(vendor_b, features, 6). score(vendor_b, support, 8).
score(vendor_b, ease_of_use, 8). score(vendor_b, delivery, 4).
score(vendor_c, cost, 60). score(vendor_c, features, 9). score(vendor_c, support, 9).
score(vendor_c, ease_of_use, 7). score(vendor_c, delivery, 9).

alternatives(As) :- setof(A, C^V^score(A, C, V), As).

% Linear min-max normalisation
normal(A, C, N) :-
    criterion(C, _, Type), score(A, C, V),
    findall(X, score(_, C, X), Xs), min_list(Xs, Min), max_list(Xs, Max),
    (   Max =:= Min -> N = 1.0
    ;   Type == benefit -> N is (V - Min) / (Max - Min)
    ;   N is (Max - V) / (Max - Min)
    ).

total(Weights, A, T) :-
    findall(W * N, ( member(C-W, Weights), normal(A, C, N) ), Terms),
    foldl([X, S0, S]>>(S is S0 + X), Terms, 0, T).

rank(Weights, Ranked) :-
    alternatives(As),
    findall(T-A, ( member(A, As), total(Weights, A, T) ), L),
    sort(0, @>=, L, Ranked).

% cell(X, Width): print X left-aligned in a column of the given width
cell(X, W) :- format(atom(A), "~w", [X]), atom_length(A, L), P is max(1, W - L),
    write(A), forall(between(1, P, _), write(' ')).

base_weights(Ws) :- findall(C-W, criterion(C, W, _), Ws).

main :-
    writeln('Decision matrix (raw scores):'),
    alternatives(As),
    write('  '), cell(criterion, 14), forall(member(A, As), cell(A, 11)), nl,
    forall(criterion(C, W, T),
           ( write('  '), cell(C, 14),
             forall(member(A, As), ( score(A, C, V), cell(V, 11) )),
             format("weight ~w (~w)~n", [W, T]) )),
    base_weights(Ws), rank(Ws, R),
    writeln('Weighted scores (normalised 0..1):'),
    forall(member(T-A, R), format("  ~w~t~14|~3f~n", [A, T])),
    R = [_-Best|_], format("Recommended: ~w~n", [Best]),
    nl, writeln('Sensitivity: what if the weight of cost changes (others rescaled)?'),
    forall(member(WC, [0.10, 0.20, 0.30, 0.40, 0.50]),
           ( findall(C-W2, ( criterion(C, W, _),
                             ( C == cost -> W2 = WC ; W2 is W * (1 - WC) / 0.70 ) ), Ws2),
             rank(Ws2, [S-B|_]),
             format("  cost weight ~2f -> best = ~w (~3f)~n", [WC, B, S]) )).
