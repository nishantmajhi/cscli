% Course: CSC380 Applied Logic
% Unit 2.3: Enthymemes - supplying the missing premise
% An enthymeme states one premise and the conclusion of a syllogism. The
% program tries every standard-form proposition relating the middle term
% to the missing term, and keeps those that make the syllogism valid
% according to the syllogistic rules (middle distributed, no illicit
% process, quality rules, no existential fallacy).
% Run: swipl -q -g main -t halt logic_enthymeme.pl

% prop(Type, Subject, Predicate)
distributes(prop(T, S, _), S) :- memberchk(T, [a, e]).
distributes(prop(T, _, P), P) :- memberchk(T, [e, o]).
negative(prop(T, _, _)) :- memberchk(T, [e, o]).
universal(prop(T, _, _)) :- memberchk(T, [a, e]).

% Valid syllogism with premises P1, P2, conclusion C = prop(_, S, P), middle M
valid(P1, P2, prop(CT, S, P), M) :-
    C = prop(CT, S, P),
    ( distributes(P1, M) ; distributes(P2, M) ), !,
    \+ ( distributes(C, X), \+ distributes(P1, X), \+ distributes(P2, X) ),
    \+ ( negative(P1), negative(P2) ),
    ( ( negative(P1) ; negative(P2) ) -> negative(C) ; \+ negative(C) ),
    \+ ( universal(P1), universal(P2), \+ universal(C) ).

text(prop(T, X, Y), Txt) :-
    ( T == a -> F = "All ~w are ~w" ; T == e -> F = "No ~w are ~w"
    ; T == i -> F = "Some ~w are ~w" ; F = "Some ~w are not ~w" ),
    format(atom(Txt), F, [X, Y]).

terms(prop(_, A, B), [A, B]).

complete(Stated, Concl) :-
    text(Stated, TS), text(Concl, TC),
    format("~nGiven: \"~w\", therefore \"~w\"~n", [TS, TC]),
    terms(Stated, ST), terms(Concl, [S, P]),
    subtract(ST, [S, P], [M]),                    % the middle term
    subtract([S, P], ST, [Missing]),              % term absent from stated premise
    findall(Txt, ( member(T, [a, e, i, o]),
                   member(Q, [prop(T, Missing, M), prop(T, M, Missing)]),
                   valid(Stated, Q, Concl, M),
                   text(Q, Txt) ), Ts),
    (   Ts == [] -> writeln('  No premise can make this a valid syllogism.')
    ;   forall(member(T, Ts), format("  missing premise could be: \"~w\"~n", [T]))
    ).

main :-
    % "Ram is a student, so he must be poor."  (class: students/poor people)
    complete(prop(a, 'people like Ram', students), prop(a, 'people like Ram', 'poor people')),
    % "Whales are mammals, so they are warm-blooded."
    complete(prop(a, whales, mammals), prop(a, whales, 'warm-blooded animals')),
    % "No fish breathe air, so no whales are fish."
    complete(prop(e, fish, 'air-breathers'), prop(e, whales, fish)),
    % "Some politicians are not honest, so some politicians are not trustworthy."
    complete(prop(o, politicians, honest), prop(o, politicians, trustworthy)).
