% Course: CSC483 Decision Support System and Expert System
% Unit 5: Fuzzy Inference Systems - the Mamdani inference process
% A fuzzy expert system for credit risk with two inputs (credit score and
% debt-to-income %) and one output (risk 0..100). Steps: fuzzification,
% rule evaluation (AND = min, OR = max), implication (clipping),
% aggregation (max) and defuzzification (centroid), each printed.
% Run: swipl -q -g main -t halt dss_fuzzy_inference.pl

trap(X, A, B, C, D, M) :-
    (   ( X =< A ; X >= D ) -> M = 0.0
    ;   X < B -> M is (X - A) / (B - A)
    ;   X =< C -> M = 1.0
    ;   M is (D - X) / (D - C)
    ).

% Input 1: credit score 300..900
mf(score, poor,      X, M) :- trap(X, 299, 300, 500, 620, M).
mf(score, fair,      X, M) :- trap(X, 550, 650, 650, 750, M).
mf(score, excellent, X, M) :- trap(X, 680, 800, 900, 901, M).
% Input 2: debt-to-income ratio 0..100 %
mf(dti, low,    X, M) :- trap(X, -1, 0, 20, 35, M).
mf(dti, medium, X, M) :- trap(X, 25, 40, 40, 55, M).
mf(dti, high,   X, M) :- trap(X, 45, 60, 100, 101, M).
% Output: risk 0..100
mf(risk, low,    X, M) :- trap(X, -1, 0, 20, 40, M).
mf(risk, medium, X, M) :- trap(X, 30, 50, 50, 70, M).
mf(risk, high,   X, M) :- trap(X, 60, 80, 100, 101, M).

% rule(Id, Antecedent, Consequent)
rule(1, and(score is excellent, dti is low),   risk is low).
rule(2, and(score is fair, dti is low),        risk is low).
rule(3, and(score is fair, dti is medium),     risk is medium).
rule(4, or(score is poor, dti is high),        risk is high).
rule(5, and(score is excellent, dti is medium), risk is low).
rule(6, and(score is excellent, dti is high),  risk is medium).

strength(V is T, In, M) :- memberchk(V-X, In), mf(V, T, X, M).
strength(and(A, B), In, M) :- strength(A, In, MA), strength(B, In, MB), M is min(MA, MB).
strength(or(A, B), In, M)  :- strength(A, In, MA), strength(B, In, MB), M is max(MA, MB).

infer(Score, DTI, Risk) :-
    In = [score-Score, dti-DTI],
    format("~nInputs: credit score = ~w, DTI = ~w%~n", [Score, DTI]),
    writeln('1. Fuzzification:'),
    forall(member(V-X, In),
           ( findall(T-M2, ( mf(V, T, X, M), M > 0, M2 is round(M * 100) / 100 ), Ms), format("     ~w: ~w~n", [V, Ms]) )),
    writeln('2. Rule evaluation (firing strengths):'),
    findall(T-W, ( rule(I, A, risk is T), strength(A, In, W),
                   ( W > 0 -> format("     rule ~w fires with ~2f -> risk is ~w~n", [I, W, T]) ; true ) ), Fired),
    writeln('3-4. Implication (clip) and aggregation (max), 5. centroid:'),
    numlist(0, 100, Ys),
    foldl([Y, N0-D0, N1-D1]>>( findall(C, ( member(T-W, Fired), mf(risk, T, Y, MY), C is min(W, MY) ), Cs),
                               max_list([0|Cs], Mu), N1 is N0 + Y * Mu, D1 is D0 + Mu ),
          Ys, 0-0, Num-Den),
    ( Den =:= 0 -> Risk = 50 ; Risk is Num / Den ),
    findall(T-M2, ( mf(risk, T, Risk, M), M > 0, M2 is round(M * 100) / 100 ), Lab),
    format("     crisp risk = ~1f  (membership ~w)~n", [Risk, Lab]).

main :-
    infer(780, 15, _),
    infer(660, 38, _),
    infer(560, 50, _).
