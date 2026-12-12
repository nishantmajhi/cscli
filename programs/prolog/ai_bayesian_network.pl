% Course: CSC266 Artificial Intelligence
% Unit 4.5: Handling Uncertain Knowledge - Bayes' rule and Bayesian networks
% Part 1: Bayes' rule for a medical test. Part 2: the burglary-alarm
% network (R&N); the full joint is a product of the conditional probability
% tables, and queries are answered by enumeration (sum over hidden variables).
% Run: swipl -q -g main -t halt ai_bayesian_network.pl

% ---- Part 1: Bayes' rule P(D|+) = P(+|D) P(D) / P(+) ----
bayes_test :-
    PD = 0.01, PPosD = 0.95, PPosNotD = 0.05,
    PPos is PPosD * PD + PPosNotD * (1 - PD),
    PDPos is PPosD * PD / PPos,
    writeln('Part 1: Bayes rule'),
    format("  P(disease) = ~w, P(+|disease) = ~w, P(+|no disease) = ~w~n", [PD, PPosD, PPosNotD]),
    format("  P(+) = ~4f~n  P(disease|+) = ~4f  (still low: the prior matters)~n", [PPos, PDPos]).

% ---- Part 2: Burglary network ----
%  Burglary   Earthquake
%        \      /
%         Alarm
%        /     \
%  JohnCalls  MaryCalls
vars([b, e, a, j, m]).

% p(Var, Value, Assignment, Prob): CPTs; Assignment is a list Var-Value
p(b, true, _, 0.001).
p(e, true, _, 0.002).
p(a, true, A, P) :- memberchk(b-B, A), memberchk(e-E, A), cpt_a(B, E, P).
p(j, true, A, P) :- memberchk(a-X, A), ( X == true -> P = 0.90 ; P = 0.05 ).
p(m, true, A, P) :- memberchk(a-X, A), ( X == true -> P = 0.70 ; P = 0.01 ).
p(V, false, A, P) :- p(V, true, A, PT), P is 1 - PT.

cpt_a(true,  true,  0.95).
cpt_a(true,  false, 0.94).
cpt_a(false, true,  0.29).
cpt_a(false, false, 0.001).

% Joint probability of a complete assignment: product of the CPT entries
joint(A, P) :-
    vars(Vs),
    foldl([V, P0, P1]>>( memberchk(V-X, A), p(V, X, A, PV), P1 is P0 * PV ), Vs, 1, P).

% enumerate(Vars, Evidence, Sum): sum the joint over all unassigned vars
enumerate([], A, P) :- joint(A, P).
enumerate([V|Vs], A, P) :-
    (   memberchk(V-_, A) -> enumerate(Vs, A, P)
    ;   enumerate(Vs, [V-true|A], P1),
        enumerate(Vs, [V-false|A], P2),
        P is P1 + P2
    ).

% query(X, Evidence, PTrue): normalised P(X = true | Evidence)
query(X, E, P) :-
    vars(Vs),
    enumerate(Vs, [X-true|E], PT),
    enumerate(Vs, [X-false|E], PF),
    P is PT / (PT + PF).

main :-
    bayes_test, nl,
    writeln('Part 2: Burglary alarm Bayesian network'),
    joint([b-false, e-false, a-true, j-true, m-true], PJ),
    format("  P(j, m, a, ~~b, ~~e) = ~6f~n", [PJ]),
    query(b, [j-true, m-true], P1),
    format("  P(Burglary | JohnCalls, MaryCalls) = ~4f~n", [P1]),
    query(e, [j-true, m-true], P2),
    format("  P(Earthquake | JohnCalls, MaryCalls) = ~4f~n", [P2]),
    query(a, [b-true], P3),
    format("  P(Alarm | Burglary) = ~4f~n", [P3]),
    query(j, [], P4),
    format("  P(JohnCalls) = ~4f~n", [P4]),
    query(b, [a-true, e-true], P5),
    format("  P(Burglary | Alarm, Earthquake) = ~4f  (explaining away)~n", [P5]),
    query(b, [a-true], P6),
    format("  P(Burglary | Alarm) = ~4f~n", [P6]).
