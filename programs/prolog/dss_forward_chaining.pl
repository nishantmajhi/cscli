% Course: CSC483 Decision Support System and Expert System
% Unit 4: Expert Systems / Unit 3: Knowledge-driven DSS - forward chaining
% A production system for order processing. Working memory holds facts;
% the recognise-act cycle finds all matching rules (the conflict set),
% picks one by conflict resolution (refraction + highest priority +
% specificity), fires it, and repeats until no rule applies.
% Run: swipl -q -g main -t halt dss_forward_chaining.pl

:- dynamic wm/1, fired/2.

% rule(Name, Priority, Conditions, Actions)   actions: add(F) / remove(F)
rule(gold_customer, 5,
     [customer(C), purchases(C, P), P > 100000], [add(category(C, gold))]).
rule(silver_customer, 4,
     [customer(C), purchases(C, P), P > 50000, P =< 100000], [add(category(C, silver))]).
rule(gold_discount, 6,
     [order(O, C, _), category(C, gold)], [add(discount(O, 15))]).
rule(silver_discount, 6,
     [order(O, C, _), category(C, silver)], [add(discount(O, 5))]).
rule(bulk_discount, 3,
     [order(O, _, Q), Q >= 100], [add(discount(O, 3))]).
rule(credit_hold, 9,
     [order(O, C, _), overdue(C)], [add(hold(O)), remove(ready(O))]).
rule(ready_to_ship, 2,
     [order(O, _, _), in_stock(O)], [add(ready(O))]).
rule(ship, 1,
     [ready(O), \+ hold(O)], [add(shipped(O))]).

initial([customer(ram), customer(sita), customer(hari),
         purchases(ram, 150000), purchases(sita, 60000), purchases(hari, 20000),
         order(o1, ram, 20), order(o2, sita, 150), order(o3, hari, 10),
         in_stock(o1), in_stock(o2), in_stock(o3), overdue(hari)]).

% match conditions against working memory (tests are ordinary goals)
match([]).
match([\+ F|Cs]) :- !, \+ wm(F), match(Cs).
match([C|Cs]) :- ( arith(C) -> call(C) ; wm(C) ), match(Cs).
arith(C) :- C =.. [Op|_], memberchk(Op, [>, <, >=, =<, =:=]).

% conflict set: instantiated rules not yet fired with these bindings and
% whose actions would change working memory
conflict_set(Set) :-
    findall(P-N-Len-Acts, ( rule(N, P, Cs, Acts), match(Cs), \+ fired(N, Acts),
                            length(Cs, Len), changes(Acts) ), Set).
changes(Acts) :- member(A, Acts), ( A = add(F) -> \+ wm(F) ; A = remove(F), wm(F) ), !.

cycle(N) :-
    conflict_set(Set),
    (   Set == [] -> F is N - 1, format("No rules match - stop after ~w rule firings.~n", [F])
    ;   sort(0, @>=, Set, [P-Name-_-Acts|_]),     % highest priority, then specificity
        length(Set, K),
        format("cycle ~w: conflict set has ~w; fire ~w (priority ~w): ~w~n", [N, K, Name, P, Acts]),
        assertz(fired(Name, Acts)),
        forall(member(A, Acts), act(A)),
        N1 is N + 1, cycle(N1)
    ).

act(add(F)) :- ( wm(F) -> true ; assertz(wm(F)) ).
act(remove(F)) :- retractall(wm(F)).

main :-
    retractall(wm(_)), retractall(fired(_, _)),
    initial(Fs), forall(member(F, Fs), assertz(wm(F))),
    cycle(1),
    writeln('Final decisions:'),
    forall(wm(category(C, K)), format("  customer ~w is ~w~n", [C, K])),
    forall(wm(order(O, C, _)),
           ( findall(D, wm(discount(O, D)), Ds), sum_list(Ds, T),
             ( wm(shipped(O)) -> S = shipped ; wm(hold(O)) -> S = 'on credit hold' ; S = pending ),
             format("  order ~w (~w): total discount ~w%, status ~w~n", [O, C, T, S]) )).
