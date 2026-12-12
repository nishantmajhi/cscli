% Course: CSC483 Decision Support System and Expert System
% Unit 5: Fuzzy Expert Systems - operations on fuzzy sets
% Discrete fuzzy sets as lists Element-Membership. Shows union (max),
% intersection (min), complement, alpha-cuts, linguistic hedges (very,
% somewhat), support/core/height, a fuzzy relation and max-min composition.
% Run: swipl -q -g main -t halt dss_fuzzy_operations.pl

% Fuzzy sets over the universe of house prices (in lakh)
young_market([10-1.0, 20-0.8, 30-0.5, 40-0.2, 50-0.0]).
cheap([10-1.0, 20-0.9, 30-0.6, 40-0.3, 50-0.1]).
large([10-0.0, 20-0.2, 30-0.5, 40-0.8, 50-1.0]).

mu(X, Set, M) :- ( memberchk(X-M, Set) -> true ; M = 0.0 ).

union(A, B, C)        :- findall(X-M, ( member(X-MA, A), mu(X, B, MB), M is max(MA, MB) ), C).
intersection_f(A, B, C) :- findall(X-M, ( member(X-MA, A), mu(X, B, MB), M is min(MA, MB) ), C).
complement(A, C)      :- findall(X-M, ( member(X-MA, A), M is 1 - MA ), C).
alpha_cut(A, Alpha, Xs) :- findall(X, ( member(X-M, A), M >= Alpha ), Xs).
very(A, C)            :- findall(X-M, ( member(X-MA, A), M is MA ** 2 ), C).       % concentration
somewhat(A, C)        :- findall(X-M, ( member(X-MA, A), M is sqrt(MA) ), C).      % dilation
support(A, Xs)        :- findall(X, ( member(X-M, A), M > 0 ), Xs).
core(A, Xs)           :- findall(X, member(X-1.0, A), Xs).
height(A, H)          :- findall(M, member(_-M, A), Ms), max_list(Ms, H).

% Fuzzy relations as lists (X,Y)-M and max-min composition R o S
rel_r([(a,p)-0.7, (a,q)-0.5, (b,p)-0.8, (b,q)-0.4]).
rel_s([(p,x)-0.9, (p,y)-0.6, (q,x)-0.1, (q,y)-0.7]).
compose(R, S, T) :-
    findall((X,Z), ( member((X,_)-_, R), member((_,Z)-_, S) ), Ps0), sort(Ps0, Ps),
    findall((X,Z)-M, ( member((X,Z), Ps),
                       findall(V, ( member((X,Y)-A, R), member((Y,Z)-B, S), V is min(A, B) ), Vs),
                       max_list(Vs, M) ), T).

show(Label, Set) :-
    format("  ~w~t~28|", [Label]),
    forall(member(X-M, Set), format("~w:~2f  ", [X, M])), nl.

main :-
    cheap(C), large(L),
    writeln('Fuzzy sets over price (lakh):'),
    show('cheap', C), show('large', L),
    union(C, L, U), show('cheap OR large (max)', U),
    intersection_f(C, L, I), show('cheap AND large (min)', I),
    complement(C, NC), show('NOT cheap (1 - mu)', NC),
    very(C, VC), show('very cheap (mu^2)', VC),
    somewhat(C, SC), show('somewhat cheap (sqrt mu)', SC),
    alpha_cut(C, 0.5, A5), format("  0.5-cut of cheap: ~w~n", [A5]),
    support(L, Sp), core(L, Co), height(I, H),
    format("  support(large) = ~w, core(large) = ~w, height(cheap AND large) = ~2f~n", [Sp, Co, H]),
    complement(C, NC2), intersection_f(C, NC2, Mid),
    show('cheap AND NOT cheap', Mid),
    writeln('  (not all 0: the law of contradiction fails for fuzzy sets)'),
    rel_r(R), rel_s(S), compose(R, S, T),
    format("Max-min composition R o S = ~w~n", [T]).
