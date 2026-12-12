% Course: CSC266 Artificial Intelligence
% Unit 4.3: Inference using Backward Chaining (goal-driven reasoning)
% A small meta-interpreter: to prove a goal, find a rule concluding it and
% prove each premise in turn. It prints the proof tree and avoids loops by
% remembering the goals currently being proved.
% Run: swipl -q -g main -t halt ai_backward_chaining.pl

% Same knowledge base as ai_forward_chaining.pl
rule([american(west), weapon(m1), sells(west, m1, nono), hostile(nono)],
     criminal(west)).
rule([missile(m1), owns(nono, m1)], sells(west, m1, nono)).
rule([missile(m1)], weapon(m1)).
rule([enemy(nono, america)], hostile(nono)).
rule([p], q).
rule([l, m], p).
rule([b, l], m).
rule([a, p], l).
rule([a, b], l).

fact(american(west)).
fact(missile(m1)).
fact(owns(nono, m1)).
fact(enemy(nono, america)).
fact(a).
fact(b).

% prove(Goal, Depth, Stack, ProofTree)
prove(G, D, _, fact(G)) :-
    fact(G), indent(D), format("~w is a known fact~n", [G]).
prove(G, D, Stack, rule(G, Subproofs)) :-
    \+ memberchk(G, Stack),                 % loop check
    rule(Premises, G),
    indent(D), format("to prove ~w, prove ~w~n", [G, Premises]),
    D1 is D + 1,
    prove_all(Premises, D1, [G|Stack], Subproofs).

prove_all([], _, _, []).
prove_all([P|Ps], D, S, [T|Ts]) :- prove(P, D, S, T), prove_all(Ps, D, S, Ts).

indent(D) :- N is D * 2, forall(between(1, N, _), write(' ')).

ask(G) :-
    format("~nQuery: ~w~n", [G]),
    (   prove(G, 1, [], Tree)
    ->  format("Result: ~w is TRUE~nProof tree: ~w~n", [G, Tree])
    ;   format("Result: ~w cannot be proved~n", [G])
    ).

main :-
    ask(criminal(west)),
    ask(q),
    ask(hostile(america)).
