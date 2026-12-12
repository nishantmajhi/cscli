% Course: CSC380 Applied Logic
% Unit 2.2: Testing Validity of Categorical Syllogisms by Venn Diagrams
% A three-circle Venn diagram (S, P, M) has 8 regions. A premise either
% shades regions (empty) or puts an X in some region (non-empty). The
% syllogism is valid if every way of filling the diagram that satisfies
% both premises also satisfies the conclusion. The program also prints the
% diagram state: regions shaded by the premises and where an X must go.
% Run: swipl -q -g main -t halt logic_venn_syllogism.pl

% Region = r(InS, InP, InM) with 0/1 entries
region(r(S, P, M)) :- member(S, [1, 0]), member(P, [1, 0]), member(M, [1, 0]).
in(s, r(1, _, _)). in(p, r(_, 1, _)). in(m, r(_, _, 1)).

model(Mod) :- findall(R, region(R), Rs), maplist([R, R-V]>>member(V, [0, 1]), Rs, Mod).

holds(a(X, Y), M) :- \+ ( member(R-1, M), in(X, R), \+ in(Y, R) ).
holds(e(X, Y), M) :- \+ ( member(R-1, M), in(X, R), in(Y, R) ).
holds(i(X, Y), M) :- member(R-1, M), in(X, R), in(Y, R), !.
holds(o(X, Y), M) :- member(R-1, M), in(X, R), \+ in(Y, R), !.

valid(P1, P2, C) :- \+ ( model(M), holds(P1, M), holds(P2, M), \+ holds(C, M) ).

% Diagram information: shaded regions = empty in every model of the premises
shaded(P1, P2, Rs) :-
    findall(R, ( region(R), \+ ( model(M), holds(P1, M), holds(P2, M), member(R-1, M) ) ), Rs).

name(r(S, P, M), N) :-
    maplist([B, L, X]>>( B =:= 1 -> X = L ; atom_concat('~', L, X) ), [S, P, M], ['S', 'P', 'M'], Ls),
    atomic_list_concat(Ls, '', N).

text(a(X, Y), T) :- t(X, TX), t(Y, TY), format(atom(T), "All ~w are ~w", [TX, TY]).
text(e(X, Y), T) :- t(X, TX), t(Y, TY), format(atom(T), "No ~w are ~w", [TX, TY]).
text(i(X, Y), T) :- t(X, TX), t(Y, TY), format(atom(T), "Some ~w are ~w", [TX, TY]).
text(o(X, Y), T) :- t(X, TX), t(Y, TY), format(atom(T), "Some ~w are not ~w", [TX, TY]).
t(s, 'S'). t(p, 'P'). t(m, 'M').

test(Name, P1, P2, C) :-
    text(P1, T1), text(P2, T2), text(C, T3),
    format("~n~w~n   ~w~n   ~w~n   therefore ~w~n", [Name, T1, T2, T3]),
    shaded(P1, P2, Sh), maplist(name, Sh, ShN),
    format("   shaded (empty) regions: ~w~n", [ShN]),
    forall(( member(P, [P1, P2]), functor(P, F, _), memberchk(F, [i, o]) ),
           ( findall(N, ( region(R), \+ memberchk(R, Sh), x_region(P, R), name(R, N) ), Xs),
             text(P, TP), format("   X for \"~w\" goes in one of: ~w~n", [TP, Xs]) )),
    ( valid(P1, P2, C) -> writeln('   VALID') ; writeln('   INVALID (Boolean standpoint: no X forced into the conclusion region)') ).

x_region(i(X, Y), R) :- in(X, R), in(Y, R).
x_region(o(X, Y), R) :- in(X, R), \+ in(Y, R).

main :-
    writeln('Regions are named by membership, e.g. S~PM = in S, not in P, in M.'),
    test('AAA-1 (Barbara)', a(m, p), a(s, m), a(s, p)),
    test('EAE-1 (Celarent)', e(m, p), a(s, m), e(s, p)),
    test('AII-3 (Datisi)', a(m, p), i(m, s), i(s, p)),
    test('AAA-2 (undistributed middle)', a(p, m), a(s, m), a(s, p)),
    test('IAI-4 (Dimaris)', i(p, m), a(m, s), i(s, p)),
    test('AAI-1 (Barbari - needs existential import)', a(m, p), a(s, m), i(s, p)).
