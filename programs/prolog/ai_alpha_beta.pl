% Course: CSC266 Artificial Intelligence
% Unit 3.5: Adversarial search - Minimax with Alpha-Beta Pruning
% Runs plain minimax and alpha-beta on the same game tree (R&N Fig. 5.5
% style) and reports which leaves alpha-beta never had to look at.
% Run: swipl -q -g main -t halt ai_alpha_beta.pl

:- dynamic visited/1.

% tree(Node, Children); leaves carry a static value
tree(a, [b, c, d]).
tree(b, [e, f, g]).
tree(c, [h, i, j]).
tree(d, [k, l, m]).
leaf(e, 3). leaf(f, 12). leaf(g, 8).
leaf(h, 2). leaf(i, 4).  leaf(j, 6).
leaf(k, 14). leaf(l, 5). leaf(m, 2).

% ---- plain minimax ----
minimax(N, _, V) :- leaf(N, V), !, assertz(visited(N)).
minimax(N, max, V) :- tree(N, Cs), maplist([C, X]>>minimax(C, min, X), Cs, Vs), max_list(Vs, V).
minimax(N, min, V) :- tree(N, Cs), maplist([C, X]>>minimax(C, max, X), Cs, Vs), min_list(Vs, V).

% ---- alpha-beta ----
% alphabeta(Node, Player, Alpha, Beta, Value)
alphabeta(N, _, _, _, V) :- leaf(N, V), !, assertz(visited(N)).
alphabeta(N, P, A, B, V) :-
    tree(N, Cs),
    ( P == max -> V0 = -1000 ; V0 = 1000 ),
    children(Cs, P, A, B, V0, V).

children([], _, _, _, V, V).
children([C|Cs], max, A, B, V0, V) :-
    alphabeta(C, min, A, B, VC),
    V1 is max(V0, VC), A1 is max(A, V1),
    (   A1 >= B
    ->  ( Cs == [] -> true ; format("  prune after ~w at a MAX node (alpha ~w >= beta ~w), skipping ~w~n", [C, A1, B, Cs]) ),
        V = V1
    ;   children(Cs, max, A1, B, V1, V)
    ).
children([C|Cs], min, A, B, V0, V) :-
    alphabeta(C, max, A, B, VC),
    V1 is min(V0, VC), B1 is min(B, V1),
    (   A >= B1
    ->  ( Cs == [] -> true ; format("  prune after ~w at a MIN node (alpha ~w >= beta ~w), skipping ~w~n", [C, A, B1, Cs]) ),
        V = V1
    ;   children(Cs, min, A, B1, V1, V)
    ).

main :-
    writeln('Game tree: a(max) -> b, c, d (min) -> leaves'),
    writeln('  b: 3 12 8   c: 2 4 6   d: 14 5 2'),
    retractall(visited(_)),
    minimax(a, max, V1),
    findall(L, visited(L), L1), length(L1, N1),
    format("Minimax value = ~w, leaves evaluated: ~w ~w~n~n", [V1, N1, L1]),
    retractall(visited(_)),
    writeln('Alpha-beta search:'),
    alphabeta(a, max, -1000, 1000, V2),
    findall(L, visited(L), L2), length(L2, N2),
    format("Alpha-beta value = ~w, leaves evaluated: ~w ~w~n", [V2, N2, L2]),
    findall(L, (leaf(L, _), \+ memberchk(L, L2)), Pruned),
    format("Leaves pruned: ~w~n", [Pruned]).
