% Course: CSC266 Artificial Intelligence
% Unit 3.3: Uninformed Search - Depth Limited Search and Iterative Deepening
% DLS is DFS that stops at a depth limit. IDS calls DLS with limits
% 0, 1, 2, ... and so finds the shallowest goal using little memory.
% Run: swipl -q -g main -t halt ai_iterative_deepening.pl

% A tree-shaped state space (child(Parent, Child))
child(a, b). child(a, c).
child(b, d). child(b, e). child(c, f). child(c, g).
child(d, h). child(d, i). child(e, j). child(f, k). child(g, l).
child(k, m).

% dls(Node, Goal, Limit, Path)
dls(Goal, Goal, _, [Goal]).
dls(Node, Goal, Limit, [Node|Path]) :-
    Limit > 0,
    L1 is Limit - 1,
    child(Node, Next),
    dls(Next, Goal, L1, Path).

% Nodes visited by DLS at a given limit, for the trace
visited(Node, _, [Node]) :- \+ child(Node, _), !.
visited(Node, 0, [Node]) :- !.
visited(Node, L, [Node|Vs]) :-
    L1 is L - 1,
    findall(C, child(Node, C), Cs),
    maplist([C, V]>>visited(C, L1, V), Cs, Vss),
    append(Vss, Vs).

ids(Start, Goal, MaxDepth) :-
    between(0, MaxDepth, Limit),
    visited(Start, Limit, Vs),
    format("  limit ~w: visits ~w~n", [Limit, Vs]),
    dls(Start, Goal, Limit, Path), !,
    format("  goal ~w found at depth ~w, path ~w~n", [Goal, Limit, Path]).
ids(_, Goal, MaxDepth) :-
    format("  goal ~w not found within depth ~w~n", [Goal, MaxDepth]).

main :-
    writeln('Depth Limited Search for k from a:'),
    forall(member(L, [2, 3]),
           ( dls(a, k, L, P) -> format("  limit ~w: found ~w~n", [L, P])
           ; format("  limit ~w: cut off, not found~n", [L]) )),
    nl, writeln('Iterative Deepening Search for k from a:'),
    ids(a, k, 5),
    nl, writeln('Iterative Deepening Search for m from a (max depth 3):'),
    ids(a, m, 3).
