% Course: CSC266 Artificial Intelligence
% Unit 2: Intelligent Agents - simple reflex and model-based vacuum agents
% The two-square vacuum world (squares a and b). The simple reflex agent
% maps the current percept straight to an action; the model-based agent
% remembers which squares it knows are clean and stops when all are clean.
% Performance measure: +1 per clean square per time step, -1 per move.
% Run: swipl -q -g main -t halt ai_vacuum_agent.pl

% ---- Simple reflex agent: condition-action rules on the percept ----
reflex_action([_, dirty], suck).
reflex_action([a, clean], right).
reflex_action([b, clean], left).

% ---- Model-based agent: internal state = list of squares known clean ----
model_action([Loc, dirty], M, suck, M1) :- !, sort([Loc|M], M1).
model_action([Loc, clean], M, A, M1) :-
    sort([Loc|M], M1),
    (   M1 == [a, b] -> A = noop          % model says everything is clean
    ;   Loc == a -> A = right
    ;   A = left
    ).

% ---- Environment ----
% world(AgentLoc, StatusA, StatusB)
percept(world(L, SA, SB), [L, S]) :- ( L == a -> S = SA ; S = SB ).

execute(suck,  world(a, _, B), world(a, clean, B)).
execute(suck,  world(b, A, _), world(b, A, clean)).
execute(right, world(_, A, B), world(b, A, B)).
execute(left,  world(_, A, B), world(a, A, B)).
execute(noop,  W, W).

score(world(_, A, B), Act, S) :-
    include(==(clean), [A, B], Cl), length(Cl, N),
    ( memberchk(Act, [left, right]) -> S is N - 1 ; S = N ).

run(_, _, W, T, Max, Total, Total) :- T > Max, !,
    format("  final world: ~w~n", [W]).
run(Type, M, W, T, Max, Acc, Total) :-
    percept(W, P),
    (   Type == reflex -> reflex_action(P, A), M1 = M
    ;   model_action(P, M, A, M1)
    ),
    execute(A, W, W1),
    score(W1, A, S), Acc1 is Acc + S,
    format("  t=~w percept ~w -> ~w~t~40|world ~w~n", [T, P, A, W1]),
    T1 is T + 1,
    run(Type, M1, W1, T1, Max, Acc1, Total).

main :-
    W0 = world(a, dirty, dirty),
    writeln('Simple reflex vacuum agent (6 steps):'),
    run(reflex, [], W0, 1, 6, 0, S1),
    format("  performance score = ~w (keeps moving forever)~n~n", [S1]),
    writeln('Model-based reflex vacuum agent (6 steps):'),
    run(model, [], W0, 1, 6, 0, S2),
    format("  performance score = ~w (stops once its model says all clean)~n", [S2]).
