% Course: CSC266 Artificial Intelligence
% Unit 4.3: Propositional Logic - Inference using Resolution (refutation)
% Clauses are lists of literals (p or n(p) for "not p"). To prove a goal,
% add its negation to the knowledge base and resolve pairs of clauses until
% the empty clause [] appears (contradiction) or nothing new can be made.
% Run: swipl -q -g main -t halt ai_resolution.pl

negate(n(P), P) :- !.
negate(P, n(P)).

% resolve(C1, C2, Resolvent): cancel one complementary pair of literals
resolve(C1, C2, R) :-
    member(L, C1), negate(L, NL), memberchk(NL, C2),
    delete(C1, L, R1), delete(C2, NL, R2),
    append(R1, R2, R0), sort(R0, R),
    \+ tautology(R).

tautology(C) :- member(L, C), negate(L, NL), memberchk(NL, C), !.

% refute(Clauses): saturate the set; succeed when [] is derived
refute(Clauses) :- sat(Clauses, 1).

sat(Clauses, _) :- memberchk([], Clauses), !.
sat(Clauses, Step) :-
    (   member(C1, Clauses), member(C2, Clauses), C1 @< C2,
        resolve(C1, C2, R),
        \+ ( member(C, Clauses), subset_clause(C, R) )   % skip subsumed/duplicate
    ->  format("  ~w: resolve ~w and ~w  =>  ~w~n", [Step, C1, C2, R]),
        S1 is Step + 1,
        sat([R|Clauses], S1)
    ;   writeln('  no new clauses can be generated'), fail
    ).

subset_clause(C, R) :- forall(member(L, C), memberchk(L, R)).

prove(KB, Goal) :-
    format("~nKB: ~w~nGoal: ~w~n", [KB, Goal]),
    negate(Goal, NG),
    format("Add negated goal: ~w~n", [[NG]]),
    (   refute([[NG]|KB])
    ->  writeln('Empty clause derived: the goal FOLLOWS from the KB.')
    ;   writeln('No contradiction: the goal does NOT follow from the KB.')
    ).

main :-
    % Wumpus-world style example (R&N): B11 <=> (P12 v P21), not B11
    % CNF:  ~B11 v P12 v P21,  ~P12 v B11,  ~P21 v B11,  ~B11
    KB1 = [[n(b11), p12, p21], [n(p12), b11], [n(p21), b11], [n(b11)]],
    prove(KB1, n(p12)),
    % P => Q, Q => R, P   |-   R
    KB2 = [[n(p), q], [n(q), r], [p]],
    prove(KB2, r),
    % P v Q, P => R     |-   R ?  (does not follow)
    KB3 = [[p, q], [n(p), r]],
    prove(KB3, r).
