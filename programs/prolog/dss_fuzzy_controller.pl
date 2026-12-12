% Course: CSC483 Decision Support System and Expert System
% Unit 5: Fuzzy Controller and Types of Fuzzy Expert Systems (Sugeno)
% A Sugeno (Takagi-Sugeno) fuzzy controller keeps a room at 24 C. Inputs:
% temperature error and its change; rule outputs are crisp heater power
% levels, and the output is the weighted average of the rule outputs.
% The controller is run in a closed loop with a simple room model.
% Run: swipl -q -g main -t halt dss_fuzzy_controller.pl

tri(X, A, B, C, M) :-
    (   X =< A -> M = 0.0 ; X >= C -> M = 0.0
    ;   X =< B -> M is (X - A) / (B - A)
    ;   M is (C - X) / (C - B) ).
% shoulders
left(X, B, C, M)  :- ( X =< B -> M = 1.0 ; X >= C -> M = 0.0 ; M is (C - X) / (C - B) ).
right(X, A, B, M) :- ( X >= B -> M = 1.0 ; X =< A -> M = 0.0 ; M is (X - A) / (B - A) ).

% error = setpoint - temperature (positive: room too cold)
err(negative, E, M) :- left(E, -3, 0, M).
err(zero,     E, M) :- tri(E, -2, 0, 2, M).
err(positive, E, M) :- right(E, 0, 3, M).
% change of error per step
der(falling, D, M) :- left(D, -1, 0, M).
der(steady,  D, M) :- tri(D, -0.5, 0, 0.5, M).
der(rising,  D, M) :- right(D, 0, 1, M).

% Sugeno rules: IF error is A AND change is B THEN power = constant (kW)
rule(positive, rising,  3.0).
rule(positive, steady,  2.5).
rule(positive, falling, 1.5).
rule(zero,     rising,  1.5).
rule(zero,     steady,  1.0).
rule(zero,     falling, 0.5).
rule(negative, _,       0.0).

control(E, D, Power) :-
    findall(W-Z, ( rule(A, B, Z), err(A, E, M1),
                   ( var(B) -> M2 = 1.0 ; der(B, D, M2) ),
                   W is min(M1, M2), W > 0 ), WZs),
    foldl([W-Z, N0-S0, N-S]>>( N is N0 + W * Z, S is S0 + W ), WZs, 0-0, Num-Den),
    ( Den =:= 0 -> Power = 0.0 ; Power is Num / Den ).

% Room model: heat gain from heater, loss to outside (outside temp 10 C)
room(T, P, T1) :- T1 is T + 0.8 * P - 0.05 * (T - 10).

simulate(_, _, Step, Max) :- Step > Max, !.
simulate(T, PrevE, Step, Max) :-
    Set = 24, E is Set - T, D is E - PrevE,
    control(E, D, P),
    format("  step ~w~t~10|  temp ~1f C  error ~2f  change ~2f  heater ~2f kW~n", [Step, T, E, D, P]),
    room(T, P, T1),
    S1 is Step + 1,
    simulate(T1, E, S1, Max).

main :-
    writeln('Sugeno fuzzy temperature controller, setpoint 24 C, start 16 C:'),
    simulate(16.0, 8.0, 1, 15),
    writeln('Single decisions:'),
    forall(member(E-D, [5-0, 1-(-0.4), 0-0, -2-0]),
           ( control(E, D, P), format("  error ~w, change ~w -> power ~2f kW~n", [E, D, P]) )).
