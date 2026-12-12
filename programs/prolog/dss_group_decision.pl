% Course: CSC483 Decision Support System and Expert System
% Unit 3: Communication-driven and Group Decision Support Systems (GDSS)
% A GDSS aggregates the preferences of a committee. Five members rank
% four project proposals; the program applies plurality, Borda count,
% Condorcet pairwise comparison and instant-runoff voting, and shows a
% Delphi-style averaging of numeric estimates over two rounds.
% Run: swipl -q -g main -t halt dss_group_decision.pl

% ballot(Member, [best, ..., worst])
ballot(m1, [erp, crm, website, mobile_app]).
ballot(m2, [crm, website, erp, mobile_app]).
ballot(m3, [website, crm, mobile_app, erp]).
ballot(m4, [erp, website, crm, mobile_app]).
ballot(m5, [mobile_app, crm, website, erp]).

options(Os) :- ballot(_, B), !, msort(B, Os).

count_sorted(Pairs, Sorted) :- sort(2, @>=, Pairs, Sorted).

plurality(R) :-
    options(Os),
    findall(O-N, ( member(O, Os), aggregate_all(count, ballot(_, [O|_]), N) ), P),
    count_sorted(P, R).

% Borda: with n options, 1st gets n-1 points, last gets 0
borda(R) :-
    options(Os), length(Os, N),
    findall(O-S, ( member(O, Os),
                   aggregate_all(sum(Pts), ( ballot(_, B), nth1(I, B, O), Pts is N - I ), S) ), P),
    count_sorted(P, R).

prefers(B, X, Y) :- nth1(I, B, X), nth1(J, B, Y), I < J.
beats(X, Y) :-
    aggregate_all(count, ( ballot(_, B), prefers(B, X, Y) ), NX),
    aggregate_all(count, ( ballot(_, B), prefers(B, Y, X) ), NY),
    NX > NY.
condorcet(W) :- options(Os), member(W, Os), forall(( member(O, Os), O \== W ), beats(W, O)), !.
condorcet(none).

% Instant runoff: repeatedly eliminate the option with fewest first places
irv(Winner) :- options(Os), irv(Os, Winner).
irv([W], W) :- !.
irv(Remaining, W) :-
    findall(O-N, ( member(O, Remaining),
                   aggregate_all(count, ( ballot(_, B), include([X]>>memberchk(X, Remaining), B, [O|_]) ), N) ),
            Counts),
    format("    round: ~w~n", [Counts]),
    (   member(O-N, Counts), aggregate_all(count, ballot(_, _), V), N * 2 > V   % majority
    ->  W = O
    ;   sort(2, @=<, Counts, [Loser-_|_]),
        subtract(Remaining, [Loser], R1),
        irv(R1, W)
    ).

% Delphi: estimates of project cost (lakh); after seeing the group median,
% members move halfway towards it in round 2
estimates([40, 55, 48, 90, 52]).
median(L, M) :- msort(L, S), length(S, N), I is N // 2 + 1, nth1(I, S, M).

main :-
    writeln('Ballots:'), forall(ballot(M, B), format("  ~w: ~w~n", [M, B])),
    plurality(P), format("Plurality (first choices):  ~w~n", [P]),
    borda(Bo),    format("Borda count:                ~w~n", [Bo]),
    condorcet(C), format("Condorcet winner:           ~w~n", [C]),
    writeln('Instant-runoff voting:'), irv(W), format("  IRV winner: ~w~n", [W]),
    nl, writeln('Delphi technique (cost estimates in lakh):'),
    estimates(E1), median(E1, M1),
    format("  round 1: ~w, median ~w~n", [E1, M1]),
    maplist([X, Y]>>(Y is round((X + M1) / 2)), E1, E2), median(E2, M2),
    max_list(E1, Mx1), min_list(E1, Mn1), max_list(E2, Mx2), min_list(E2, Mn2),
    format("  round 2: ~w, median ~w~n", [E2, M2]),
    S1 is Mx1 - Mn1, S2 is Mx2 - Mn2,
    format("  spread fell from ~w to ~w: the group converges~n", [S1, S2]).
