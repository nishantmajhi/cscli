% Course: CSC380 Applied Logic
% Unit 2.1: Categorical Propositions - quality, quantity, distribution and
% the Square of Opposition.
% A, E, I, O propositions about subject S and predicate P. The program
% prints their standard form, quality, quantity and distributed terms, and
% derives the square-of-opposition relations; truth values are then
% inferred from one given proposition (traditional, with existential import).
% Run: swipl -q -g main -t halt logic_categorical_propositions.pl

% form(Type, StandardForm, Quantity, Quality)
form(a, 'All S are P',      universal,  affirmative).
form(e, 'No S are P',       universal,  negative).
form(i, 'Some S are P',     particular, affirmative).
form(o, 'Some S are not P', particular, negative).

% Distribution: universal propositions distribute the subject,
% negative propositions distribute the predicate.
distributed(T, subject)   :- form(T, _, universal, _).
distributed(T, predicate) :- form(T, _, _, negative).

% Square of opposition (traditional)
relation(a, o, contradictories).  relation(e, i, contradictories).
relation(a, e, contraries).       relation(i, o, subcontraries).
relation(a, i, subalternation).   relation(e, o, subalternation).
rel(X, Y, R) :- relation(X, Y, R) ; relation(Y, X, R).

% infer(GivenType, GivenValue, OtherType, OtherValue)
%  contradictories: opposite truth values
%  contraries: cannot both be true   (A true -> E false; A false -> E undetermined)
%  subcontraries: cannot both be false (I false -> O true)
%  subalternation: truth flows down (A -> I), falsity flows up (I false -> A false)
infer(X, V, X, V) :- !.
infer(X, V, Y, W) :- rel(X, Y, contradictories), !, ( V == true -> W = false ; W = true ).
infer(X, true,  Y, false) :- rel(X, Y, contraries), !.
infer(X, false, Y, true)  :- rel(X, Y, subcontraries), !.
infer(X, true,  Y, true)  :- relation(X, Y, subalternation), !.   % superaltern true
infer(X, false, Y, false) :- relation(Y, X, subalternation), !.   % subaltern false
infer(X, V, Y, W) :-                                              % two-step: via contradictory
    rel(X, Z, contradictories), Z \== Y,
    ( V == true -> VZ = false ; VZ = true ),
    infer_direct(Z, VZ, Y, W), !.
infer(_, _, _, undetermined).

infer_direct(X, true,  Y, false) :- rel(X, Y, contraries).
infer_direct(X, false, Y, true)  :- rel(X, Y, subcontraries).
infer_direct(X, true,  Y, true)  :- relation(X, Y, subalternation).
infer_direct(X, false, Y, false) :- relation(Y, X, subalternation).

instance(a, S, P, Txt) :- format(atom(Txt), "All ~w are ~w", [S, P]).
instance(e, S, P, Txt) :- format(atom(Txt), "No ~w are ~w", [S, P]).
instance(i, S, P, Txt) :- format(atom(Txt), "Some ~w are ~w", [S, P]).
instance(o, S, P, Txt) :- format(atom(Txt), "Some ~w are not ~w", [S, P]).

main :-
    writeln('Type  Form               Quantity    Quality      Distributed'),
    forall(form(T, F, Qn, Ql),
           ( findall(D, distributed(T, D), Ds), upcase_atom(T, U),
             format("~w     ~w~t~25|~w~t~37|~w~t~50|~w~n", [U, F, Qn, Ql, Ds]) )),
    nl, writeln('Square of opposition:'),
    forall(relation(X, Y, R), ( upcase_atom(X, UX), upcase_atom(Y, UY),
                                format("  ~w - ~w : ~w~n", [UX, UY, R]) )),
    forall(member(G-V, [a-true, a-false, i-true, o-false, e-true]),
           ( instance(G, politicians, honest, Txt), upcase_atom(G, UG),
             format("~nGiven: (~w) \"~w\" is ~w~n", [UG, Txt, V]),
             forall(( member(Y, [a, e, i, o]), Y \== G ),
                    ( infer(G, V, Y, W), instance(Y, politicians, honest, TY),
                      upcase_atom(Y, UY), format("   (~w) ~w~t~45|: ~w~n", [UY, TY, W]) )) )).
