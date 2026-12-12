% Course: CSC266 Artificial Intelligence
% Unit 4.3: Inference using Forward Chaining (data-driven reasoning)
% Rules are stored as rule(Name, [Premises], Conclusion). Starting from the
% initial facts, any rule whose premises are all known fires and adds its
% conclusion, until nothing new can be derived or the goal is reached.
% Run: swipl -q -g main -t halt ai_forward_chaining.pl

:- dynamic fact/1.

% Example from Russell & Norvig: "It is a crime for an American to sell
% weapons to hostile nations ..." in propositional (ground) form, plus a
% small extra rule set.
rule(r1, [american(west), weapon(m1), sells(west, m1, nono), hostile(nono)],
         criminal(west)).
rule(r2, [missile(m1), owns(nono, m1)], sells(west, m1, nono)).
rule(r3, [missile(m1)], weapon(m1)).
rule(r4, [enemy(nono, america)], hostile(nono)).

% A second, purely propositional example: P => Q, L & M => P, ...
rule(r5, [p], q).
rule(r6, [l, m], p).
rule(r7, [b, l], m).
rule(r8, [a, p], l).
rule(r9, [a, b], l).

initial_facts([american(west), missile(m1), owns(nono, m1),
               enemy(nono, america), a, b]).

% forward(Goal): repeat passes over the rules until fixpoint
forward :-
    rule(Name, Premises, Concl),
    \+ fact(Concl),
    forall(member(P, Premises), fact(P)),
    !,
    format("  fire ~w: ~w  =>  ~w~n", [Name, Premises, Concl]),
    assertz(fact(Concl)),
    forward.
forward :- writeln('  no more rules can fire (fixpoint reached).').

main :-
    retractall(fact(_)),
    initial_facts(Fs),
    forall(member(F, Fs), assertz(fact(F))),
    format("Initial facts: ~w~n", [Fs]),
    writeln('Forward chaining:'),
    forward,
    findall(F, fact(F), All),
    format("All derived facts: ~w~n", [All]),
    ( fact(criminal(west)) -> writeln('Goal criminal(west) is PROVED.')
    ; writeln('Goal criminal(west) is NOT proved.') ),
    ( fact(q) -> writeln('Goal q is PROVED.') ; writeln('Goal q is NOT proved.') ).
