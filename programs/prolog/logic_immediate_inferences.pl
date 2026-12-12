% Course: CSC380 Applied Logic
% Unit 2.1: Immediate Inferences - conversion, obversion, contraposition
% Each categorical proposition is a constraint on the four regions of a
% two-circle Venn diagram (S only, S and P, P only, neither). An inference
% is valid (Boolean standpoint) if every diagram that makes the premise
% true makes the conclusion true. "By limitation" inferences need the
% extra assumption that S exists (existential import).
% Run: swipl -q -g main -t halt logic_immediate_inferences.pl

% A term is a class name or non(Class). A proposition is p(Type, S, P).
% Regions are pairs in(S)/out(S) x in(P)/out(P), each empty (0) or not (1).
regions([r(1,1), r(1,0), r(0,1), r(0,0)]).   % r(InS, InP)

% member of term T in region r(Xs, Xp), given base classes s and p
in_term(s, r(1, _)).        in_term(p, r(_, 1)).
in_term(non(T), R) :- \+ in_term(T, R).

% model: list of Region-Occupied
model(M) :- regions(Rs), maplist([R, R-V]>>member(V, [0, 1]), Rs, M).

holds(p(a, S, P), M) :- \+ ( member(R-1, M), in_term(S, R), \+ in_term(P, R) ).
holds(p(e, S, P), M) :- \+ ( member(R-1, M), in_term(S, R), in_term(P, R) ).
holds(p(i, S, P), M) :- member(R-1, M), in_term(S, R), in_term(P, R), !.
holds(p(o, S, P), M) :- member(R-1, M), in_term(S, R), \+ in_term(P, R), !.

exists(T, M) :- member(R-1, M), in_term(T, R), !.

valid(Prem, Concl) :- \+ ( model(M), holds(Prem, M), \+ holds(Concl, M) ).
valid_with_import(Prem, Concl) :-
    Prem = p(_, S, _),
    \+ ( model(M), exists(S, M), holds(Prem, M), \+ holds(Concl, M) ).

% The three operations
converse(p(T, S, P), p(T, P, S)).
obverse(p(a, S, P), p(e, S, non(P))).
obverse(p(e, S, P), p(a, S, non(P))).
obverse(p(i, S, P), p(o, S, non(P))).
obverse(p(o, S, P), p(i, S, non(P))).
contrapositive(p(T, S, P), p(T, NP, NS)) :- comp(P, NP), comp(S, NS).
comp(non(X), X) :- !.
comp(X, non(X)).
% Limitation: A -> I (conversion of A), E -> O (contraposition of E)
limited(p(a, S, P), p(i, P, S)).
limited(p(e, S, P), p(o, non(P), non(S))).

text(p(T, S, P), Txt) :-
    nm(S, NS), nm(P, NP),
    ( T == a -> F = "All ~w are ~w" ; T == e -> F = "No ~w are ~w"
    ; T == i -> F = "Some ~w are ~w" ; F = "Some ~w are not ~w" ),
    format(atom(Txt), F, [NS, NP]).
nm(s, 'S'). nm(p, 'P').
nm(non(X), N) :- nm(X, N0), atom_concat('non-', N0, N).

report(Op, Prem, Concl) :-
    text(Prem, A), text(Concl, B),
    (   valid(Prem, Concl) -> V = 'VALID'
    ;   valid_with_import(Prem, Concl) -> V = 'valid only with existential import'
    ;   V = 'INVALID'
    ),
    format("  ~w~t~18|~w  =>  ~w~t~68|~w~n", [Op, A, B, V]).

main :-
    forall(member(T, [a, e, i, o]),
           ( P = p(T, s, p), upcase_atom(T, U), format("~nType ~w:~n", [U]),
             converse(P, C), report(conversion, P, C),
             obverse(P, O), report(obversion, P, O),
             contrapositive(P, K), report(contraposition, P, K),
             ( limited(P, L) -> report('by limitation', P, L) ; true ) )).
