% Course: CSC266 Artificial Intelligence
% Unit 4.4: Inference with FOPL - Unification and lifting
% Implements the unification algorithm (with occurs check) on our own
% term representation: v(Name) is a variable, f(Args) style compound terms
% are ordinary Prolog terms. Prints the most general unifier (MGU) or failure.
% Run: swipl -q -g main -t halt ai_unification.pl

% unify(T1, T2, SubstIn, SubstOut); substitution = list of Var=Term
unify(X, Y, S, S) :- X == Y, !.
unify(v(X), T, S0, S) :- !, unify_var(X, T, S0, S).
unify(T, v(X), S0, S) :- !, unify_var(X, T, S0, S).
unify(T1, T2, S0, S) :-
    compound(T1), compound(T2),
    T1 =.. [F|A1], T2 =.. [F|A2],          % same functor ...
    length(A1, N), length(A2, N), !,       % ... and same arity
    unify_args(A1, A2, S0, S).

unify_args([], [], S, S).
unify_args([A|As], [B|Bs], S0, S) :-
    apply_subst(S0, A, A1), apply_subst(S0, B, B1),
    unify(A1, B1, S0, S1),
    unify_args(As, Bs, S1, S).

unify_var(X, T, S0, S) :- memberchk(X=V, S0), !, unify(V, T, S0, S).
unify_var(X, T, S0, S) :-
    apply_subst(S0, T, T1),
    ( T1 == v(X) -> S = S0
    ; \+ occurs(X, T1),                    % occurs check: x = f(x) fails
      compose(S0, X, T1, S) ).

occurs(X, v(X)) :- !.
occurs(X, T) :- compound(T), T \= v(_), T =.. [_|As], member(A, As), occurs(X, A), !.

% add X=T and apply it to the existing bindings
compose(S0, X, T, [X=T|S1]) :-
    findall(Y=U1, ( member(Y=U, S0), apply_subst([X=T], U, U1) ), S1).

apply_subst(S, v(X), T) :- memberchk(X=T0, S), !, apply_subst(S, T0, T).
apply_subst(_, v(X), v(X)) :- !.
apply_subst(S, T, T1) :- compound(T), !, T =.. [F|As], maplist(apply_subst(S), As, Bs), T1 =.. [F|Bs].
apply_subst(_, T, T).

% Pretty printing: v(x) printed as x, constants as written
show(v(X), X) :- !.
show(T, S) :- compound(T), !, T =.. [F|As], maplist(show, As, Ss),
    atomic_list_concat(Ss, ',', A), format(atom(S), "~w(~w)", [F, A]).
show(T, T).

test(T1, T2) :-
    show(T1, S1), show(T2, S2),
    format("unify ~w  with  ~w~n", [S1, S2]),
    (   unify(T1, T2, [], S)
    ->  findall(P, ( member(X=T, S), show(T, ST), format(atom(P), "~w/~w", [ST, X]) ), Ps),
        atomic_list_concat(Ps, ', ', PS),
        apply_subst(S, T1, R), show(R, SR),
        format("   MGU = {~w}~n   result: ~w~n", [PS, SR])
    ;   writeln('   FAIL - not unifiable')
    ).

main :-
    % The classic R&N examples with Knows(John, x)
    test(knows(john, v(x)), knows(john, jane)),
    test(knows(john, v(x)), knows(v(y), bill)),
    test(knows(john, v(x)), knows(v(y), mother(v(y)))),
    test(knows(john, v(x)), knows(v(x), elizabeth)),
    test(p(v(x), f(v(y)), v(z)), p(a, f(b), g(v(x)))),
    test(p(v(x), v(x)), p(f(v(y)), f(a))),
    test(v(x), f(v(x))),                          % occurs check
    test(f(a, b), g(a, b)),
    nl, writeln('Prolog''s own =/2 (no occurs check by default) for comparison:'),
    ( knows(john, X) = knows(Y, mother(Y)) -> format("   X = ~w, Y = ~w~n", [X, Y]) ; true ),
    ( unify_with_occurs_check(Z, f(Z)) -> true ; writeln('   unify_with_occurs_check(Z, f(Z)) fails') ).
