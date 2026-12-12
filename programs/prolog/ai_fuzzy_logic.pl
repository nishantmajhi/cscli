% Course: CSC266 Artificial Intelligence
% Unit 4.6: Fuzzy Logic - membership functions, fuzzy operators, inference
% Triangular/trapezoidal membership functions, fuzzy AND (min), OR (max),
% NOT (1 - x), and a three-rule fan-speed controller with centroid
% defuzzification.
% Run: swipl -q -g main -t halt ai_fuzzy_logic.pl

% trapezoid(X, A, B, C, D, Mu): rises A..B, flat B..C, falls C..D
trapezoid(X, A, B, C, D, Mu) :-
    (   ( X =< A ; X >= D ) -> Mu = 0.0
    ;   X < B  -> Mu is (X - A) / (B - A)
    ;   X =< C -> Mu = 1.0
    ;   Mu is (D - X) / (D - C)
    ).
triangle(X, A, B, C, Mu) :- trapezoid(X, A, B, B, C, Mu).

% Temperature (deg C) fuzzy sets
temp(cold, X, M) :- trapezoid(X, -100, -100, 10, 20, M).
temp(warm, X, M) :- triangle(X, 15, 25, 35, M).
temp(hot,  X, M) :- trapezoid(X, 30, 40, 100, 100, M).

% Fan speed (0..100 %) fuzzy sets
speed(slow,   Y, M) :- trapezoid(Y, -1, 0, 20, 50, M).
speed(medium, Y, M) :- triangle(Y, 30, 50, 70, M).
speed(fast,   Y, M) :- trapezoid(Y, 50, 80, 100, 101, M).

f_and(A, B, C) :- C is min(A, B).
f_or(A, B, C)  :- C is max(A, B).
f_not(A, C)    :- C is 1 - A.

% Rules: IF temp is cold THEN speed slow; warm -> medium; hot -> fast
rule(cold, slow). rule(warm, medium). rule(hot, fast).

% Mamdani inference: clip each output set at its rule strength, combine
% with max, then take the centroid of the resulting shape.
fan_speed(T, Speed) :-
    findall(Out-W, ( rule(In, Out), temp(In, T, W) ), Fired),
    numlist(0, 100, Ys),
    foldl([Y, N0-D0, N1-D1]>>(
              findall(C, ( member(O-W, Fired), speed(O, Y, MY), C is min(W, MY) ), Cs),
              max_list([0|Cs], Mu),
              N1 is N0 + Y * Mu, D1 is D0 + Mu ),
          Ys, 0-0, Num-Den),
    ( Den =:= 0 -> Speed = 0 ; Speed is Num / Den ).

main :-
    writeln('Membership of temperatures in cold / warm / hot:'),
    forall(member(T, [5, 18, 25, 32, 45]),
           ( temp(cold, T, C), temp(warm, T, W), temp(hot, T, H),
             format("  ~w C: cold=~2f warm=~2f hot=~2f~n", [T, C, W, H]) )),
    temp(warm, 32, A), temp(hot, 32, B),
    f_and(A, B, And), f_or(A, B, Or), f_not(A, NotA),
    format("At 32 C: warm AND hot = ~2f, warm OR hot = ~2f, NOT warm = ~2f~n", [And, Or, NotA]),
    writeln('Fuzzy fan controller (centroid defuzzification):'),
    forall(member(T, [5, 18, 25, 32, 45]),
           ( fan_speed(T, S), format("  temperature ~w C -> fan speed ~1f %~n", [T, S]) )).
