% Course: CSC266 Artificial Intelligence
% Unit 3.4: Informed Search - Simulated Annealing
% Minimises a bumpy function. A worse move is accepted with probability
% exp(-dE / T); the temperature T is lowered slowly, so the search can
% escape local minima early and settles down later.
% Run: swipl -q -g main -t halt ai_simulated_annealing.pl

% Energy (cost) to minimise on x in 0..30: many local minima, global minimum at x = 24
energy(X, E) :- E is (X - 22) ** 2 / 10 + 8 * sin(X).

neighbour(X, N) :-
    random_member(D, [-3, -2, -1, 1, 2, 3]),
    N0 is X + D, N is max(0, min(30, N0)).

% anneal(X, T, Step, BestSoFar, Best)
anneal(X, T, Step, B, B) :- T < 0.01, !,
    format("Stopped after ~w steps (T < 0.01), current x = ~w~n", [Step, X]).
anneal(X, T, Step, B0, Best) :-
    energy(X, E),
    neighbour(X, N), energy(N, EN),
    DE is EN - E,
    (   DE =< 0 -> X1 = N                          % better: always move
    ;   P is exp(-DE / T), random(R),
        ( R < P -> X1 = N ; X1 = X )               % worse: move with prob P
    ),
    energy(X1, E1), energy(B0, EB),
    ( E1 < EB -> B1 = X1 ; B1 = B0 ),
    ( Step mod 200 =:= 0
    -> format("  step ~t~w~12|  T = ~4f  x = ~w  E = ~3f~n", [Step, T, X1, E1])
    ;  true ),
    T1 is T * 0.995,                               % geometric cooling schedule
    S1 is Step + 1,
    anneal(X1, T1, S1, B1, Best).

main :-
    set_random(seed(99)),
    writeln('Minimise E(x) = (x-22)^2/10 + 8 sin(x), x in 0..30, start x = 2'),
    anneal(2, 20.0, 0, 2, Best),
    energy(Best, EB),
    format("Best state found: x = ~w, E = ~4f~n", [Best, EB]),
    findall(E-X, (between(0, 30, X), energy(X, E)), All), min_member(EM-XM, All),
    format("True global minimum (exhaustive check): x = ~w, E = ~4f~n", [XM, EM]).
