% Course: CSC266 Artificial Intelligence
% Unit 3.4: Informed Search - Hill Climbing (steepest ascent)
% Part 1 maximises f(x) = -(x-7)^2 + 49 over integers, moving to the best
% neighbour until no neighbour is better. Part 2 shows how hill climbing
% gets stuck on a local maximum of a bumpy landscape, and random restarts.
% Run: swipl -q -g main -t halt ai_hill_climbing.pl

% ---- Part 1: a single smooth hill ----
f1(X, V) :- V is 49 - (X - 7) ** 2.

% ---- Part 2: a landscape with local maxima, x in 0..20 ----
landscape([1,3,5,4,2,3,6,9,7,5,4,6,8,10,13,11,9,7,8,6,4]).
f2(X, V) :- landscape(L), nth0(X, L, V).
in_range(X) :- X >= 0, X =< 20.

% hill_climb(+Eval, +Current, -Peak): Eval is f1 or f2
hill_climb(Eval, X, Peak) :-
    call(Eval, X, V),
    format("  at x = ~w, value = ~w~n", [X, V]),
    findall(VN-N, ( member(D, [-1, 1]), N is X + D, ok(Eval, N), call(Eval, N, VN) ), Ns),
    max_member(BestV-Best, Ns),
    (   BestV > V
    ->  hill_climb(Eval, Best, Peak)
    ;   Peak = X,
        format("  no better neighbour: stop at x = ~w (value ~w)~n", [X, V])
    ).

ok(f1, _).
ok(f2, X) :- in_range(X).

% Quiet version for random restarts
climb_quiet(X, Peak) :-
    f2(X, V),
    findall(VN-N, ( member(D, [-1, 1]), N is X + D, in_range(N), f2(N, VN) ), Ns),
    max_member(BestV-Best, Ns),
    ( BestV > V -> climb_quiet(Best, Peak) ; Peak = X ).

main :-
    writeln('Part 1: maximise f(x) = -(x-7)^2 + 49 starting at x = 0'),
    hill_climb(f1, 0, P1), format("Peak found: x = ~w~n~n", [P1]),
    landscape(L), format("Part 2: landscape ~w~n", [L]),
    writeln('Start at x = 0:'),
    hill_climb(f2, 0, P2), f2(P2, V2),
    format("Stuck on a LOCAL maximum at x = ~w (value ~w); global max is 13 at x = 14~n~n", [P2, V2]),
    writeln('Random-restart hill climbing (5 restarts, fixed seed):'),
    set_random(seed(7)),
    findall(V-X0-P,
            ( between(1, 5, _), random_between(0, 20, X0),
              climb_quiet(X0, P), f2(P, V),
              format("  restart from x = ~w -> peak x = ~w, value ~w~n", [X0, P, V]) ),
            Rs),
    max_member(BV-_-BP, Rs),
    format("Best of restarts: x = ~w, value = ~w~n", [BP, BV]).
