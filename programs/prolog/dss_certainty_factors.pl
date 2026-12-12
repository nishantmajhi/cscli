% Course: CSC483 Decision Support System and Expert System
% Unit 4: Expert Systems - handling uncertainty with certainty factors
% The MYCIN certainty-factor model: CF = MB - MD, combining evidence for
% one hypothesis from several rules, conjunction (min), disjunction (max)
% and chaining (rule CF x premise CF), shown on worked examples.
% Run: swipl -q -g main -t halt dss_certainty_factors.pl

% CF from measures of belief and disbelief
cf_from(MB, MD, CF) :- CF is MB - MD.

% Parallel combination of two CFs for the same hypothesis
combine(A, B, C) :- A >= 0, B >= 0, !, C is A + B * (1 - A).
combine(A, B, C) :- A < 0, B < 0, !, C is A + B * (1 + A).
combine(A, B, C) :- C is (A + B) / (1 - min(abs(A), abs(B))).

combine_all(CFs, C) :- foldl([X, A0, A]>>combine(A0, X, A), CFs, 0, C).

cf_and(Cs, C) :- min_list(Cs, C).
cf_or(Cs, C)  :- max_list(Cs, C).

% Serial (chained) rule: IF E THEN H (rule CF); evidence CF(E)
cf_rule(RuleCF, EvidenceCF, C) :- ( EvidenceCF > 0 -> C is RuleCF * EvidenceCF ; C = 0 ).

interpret(C, T) :-
    (   C >= 0.8  -> T = 'definitely'
    ;   C >= 0.6  -> T = 'almost certainly'
    ;   C >= 0.4  -> T = 'probably'
    ;   C >= 0.2  -> T = 'maybe'
    ;   C > -0.2  -> T = 'unknown'
    ;   C > -0.6  -> T = 'probably not'
    ;   T = 'definitely not'
    ).

show(Label, C) :- interpret(C, T), format("  ~w~t~50|~3f  (~w)~n", [Label, C, T]).

main :-
    writeln('1. CF = MB - MD'),
    cf_from(0.7, 0.1, C1), show('MB = 0.7, MD = 0.1', C1),
    writeln('2. Combining two rules supporting the same hypothesis'),
    combine(0.6, 0.5, C2), show('CF1 = 0.6, CF2 = 0.5', C2),
    combine(0.6, -0.4, C3), show('CF1 = 0.6, CF2 = -0.4 (conflicting)', C3),
    combine(-0.3, -0.5, C4), show('CF1 = -0.3, CF2 = -0.5', C4),
    combine_all([0.3, 0.3, 0.3, 0.3], C5), show('four weak rules of CF 0.3', C5),
    writeln('3. Conjunction and disjunction of evidence'),
    cf_and([0.9, 0.6, 0.8], C6), show('E1 AND E2 AND E3 with 0.9, 0.6, 0.8', C6),
    cf_or([0.2, 0.7], C7), show('E1 OR E2 with 0.2, 0.7', C7),
    writeln('4. Worked example: loan default risk'),
    writeln('   R1: IF low_income AND high_debt THEN default (0.7)'),
    writeln('   R2: IF missed_payments THEN default (0.6)'),
    writeln('   Evidence: low_income 0.8, high_debt 0.9, missed_payments 0.5'),
    cf_and([0.8, 0.9], E1), cf_rule(0.7, E1, R1), show('R1 contributes 0.7 x min(0.8, 0.9)', R1),
    cf_rule(0.6, 0.5, R2), show('R2 contributes 0.6 x 0.5', R2),
    combine(R1, R2, Total), show('Combined CF(default)', Total).
