% Course: CSC483 Decision Support System and Expert System
% Unit 4: Expert Systems - backward chaining with WHY and HOW explanation
% Goal-driven reasoning for a supplier-selection decision. To prove a goal
% the engine finds rules concluding it and proves their conditions; it
% records the proof so it can explain HOW a decision was reached, and the
% chain of goals so it can explain WHY a sub-goal is being examined.
% Run: swipl -q -g main -t halt dss_backward_chaining.pl

% if(Conclusion, Conditions)
if(select(S),        [reliable(S), affordable(S), meets_quality(S)]).
if(reliable(S),      [on_time_rate(S, R), R >= 95]).
if(reliable(S),      [long_term_partner(S), on_time_rate(S, R), R >= 90]).
if(affordable(S),    [price(S, P), budget(B), P =< B]).
if(meets_quality(S), [iso_certified(S)]).
if(meets_quality(S), [defect_rate(S, D), D < 1.0]).

% Facts (database of the DSS)
fact(supplier(alpha)). fact(supplier(beta)). fact(supplier(gamma)).
fact(on_time_rate(alpha, 97)). fact(on_time_rate(beta, 92)). fact(on_time_rate(gamma, 88)).
fact(long_term_partner(beta)).
fact(price(alpha, 520)). fact(price(beta, 450)). fact(price(gamma, 400)).
fact(budget(500)).
fact(iso_certified(beta)). fact(iso_certified(gamma)).
fact(defect_rate(alpha, 0.5)).

% prove(Goal, WhyStack, Proof)
prove(G, _, test(G)) :- G =.. [Op|_], memberchk(Op, [>=, =<, <, >]), !, call(G).
prove(G, _, fact(G)) :- fact(G).
prove(G, Why, rule(G, Ps)) :-
    if(G, Conds),
    prove_all(Conds, [G|Why], Ps).
prove_all([], _, []).
prove_all([C|Cs], W, [P|Ps]) :- prove(C, W, P), prove_all(Cs, W, Ps).

% WHY: show the chain of goals above a sub-goal
why(Sub, Top) :-
    format("WHY is ~w being examined?~n", [Sub]),
    ( prove_why(Top, Sub, [Top], Chain) -> true ; Chain = [] ),
    forall(member(G, Chain), format("   because it is needed to establish ~w~n", [G])).
prove_why(G, Sub, Stack, Stack) :- if(G, Cs), memberchk(Sub, Cs), !.
prove_why(G, Sub, Stack, Chain) :- if(G, Cs), member(C, Cs), \+ fact(C),
    \+ ( C =.. [Op|_], memberchk(Op, [>=, =<, <, >]) ),
    prove_why(C, Sub, [C|Stack], Chain).

% HOW: print the proof tree
how(fact(F), D) :- tab(D), format("~w is a recorded fact~n", [F]).
how(test(T), D) :- tab(D), format("~w holds~n", [T]).
how(rule(G, Ps), D) :- tab(D), format("~w because:~n", [G]), D1 is D + 3,
    forall(member(P, Ps), how(P, D1)).

main :-
    writeln('Decision: which supplier should be selected?'),
    forall(fact(supplier(S)),
           (   prove(select(S), [], Proof)
           ->  format("~n~w: SELECTED~nHOW:~n", [S]), how(Proof, 3)
           ;   format("~n~w: rejected~n", [S]),
               forall(member(C, [reliable(S), affordable(S), meets_quality(S)]),
                      ( prove(C, [], _) -> true ; format("   fails: ~w~n", [C]) ))
           )),
    nl, why(on_time_rate(beta, 92), select(beta)).
