% Course: CSC483 Decision Support System and Expert System
% Unit 1.3 / Unit 3: Decision making process and Model-driven DSS -
% decision analysis under uncertainty and risk.
% A payoff table (alternatives x states of nature) is analysed with the
% maximax, maximin, minimax regret, Hurwicz and Laplace criteria, then with
% probabilities: expected monetary value (EMV) and the expected value of
% perfect information (EVPI).
% Run: swipl -q -g main -t halt dss_decision_analysis.pl

states([high_demand, medium_demand, low_demand]).
probabilities([0.3, 0.5, 0.2]).
% payoff(Alternative, [payoff per state]) in thousand rupees
payoff(large_factory,  [200, 50, -120]).
payoff(small_factory,  [90, 60, -10]).
payoff(outsource,      [60, 40, 20]).
payoff(do_nothing,     [0, 0, 0]).

alts(As) :- findall(A, payoff(A, _), As).

best_by(Label, Measure, Better) :-
    alts(As),
    findall(V-A, ( member(A, As), call(Measure, A, V) ), L),
    ( Better == max -> max_member(BV-BA, L) ; min_member(BV-BA, L) ),
    format("  ~w~t~26|choose ~w~t~50|(value ~2f)~n", [Label, BA, BV]).

maximax(A, V) :- payoff(A, P), max_list(P, V).
maximin(A, V) :- payoff(A, P), min_list(P, V).
laplace(A, V) :- payoff(A, P), sum_list(P, S), length(P, N), V is S / N.
hurwicz(Alpha, A, V) :- maximax(A, Mx), maximin(A, Mn), V is Alpha * Mx + (1 - Alpha) * Mn.

% Regret = best payoff in that state - payoff
regret_row(A, R) :-
    payoff(A, P), states(Ss), length(Ss, N), numlist(1, N, Is),
    findall(Rg, ( member(I, Is), nth1(I, P, X),
                  findall(Y, ( payoff(_, Q), nth1(I, Q, Y) ), Ys), max_list(Ys, B),
                  Rg is B - X ), R).
max_regret(A, V) :- regret_row(A, R), max_list(R, V).

emv(A, V) :- payoff(A, P), probabilities(Pr),
    foldl([X, Y, S0, S]>>(S is S0 + X * Y), P, Pr, 0, V).

evpi(E) :-
    probabilities(Pr), length(Pr, N), numlist(1, N, Is),
    findall(B * Pi, ( member(I, Is), nth1(I, Pr, Pi),
                      findall(Y, ( payoff(_, Q), nth1(I, Q, Y) ), Ys), max_list(Ys, B) ), Ts),
    foldl([T, S0, S]>>(S is S0 + T), Ts, 0, EVwPI),
    alts(As), findall(V, ( member(A, As), emv(A, V) ), Vs), max_list(Vs, Best),
    E is EVwPI - Best,
    format("  Expected value with perfect information = ~2f~n", [EVwPI]),
    format("  Best EMV = ~2f, so EVPI = ~2f (most one should pay for a perfect forecast)~n", [Best, E]).

main :-
    states(Ss), probabilities(Pr),
    format("Payoff table (states ~w, probabilities ~w):~n", [Ss, Pr]),
    forall(payoff(A, P), format("  ~w~t~18|~w~n", [A, P])),
    writeln('Regret table:'),
    forall(payoff(A, _), ( regret_row(A, R), format("  ~w~t~18|~w~n", [A, R]) )),
    nl, writeln('Decision under uncertainty (no probabilities):'),
    best_by('Maximax (optimist)', maximax, max),
    best_by('Maximin (pessimist)', maximin, max),
    best_by('Minimax regret', max_regret, min),
    best_by('Hurwicz (alpha = 0.6)', hurwicz(0.6), max),
    best_by('Laplace (equal chance)', laplace, max),
    nl, writeln('Decision under risk (with probabilities):'),
    forall(payoff(A, _), ( emv(A, V), format("  EMV(~w) = ~2f~n", [A, V]) )),
    best_by('Maximum EMV', emv, max),
    evpi(_).
