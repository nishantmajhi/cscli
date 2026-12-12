% Course: CSC380 Applied Logic
% Unit 4: Quantification Theory - quantifiers, categorical propositions,
% proving validity and proving invalidity with finite models.
% Formulas use all(X, F), some(X, F), and, or, not, imp. The program
% (1) translates A/E/I/O into quantifier form, (2) evaluates formulas in a
% small model, and (3) proves invalidity by searching for a counter-model
% over domains of size 1, 2, 3 (the "model universe" method).
% Run: swipl -q -g main -t halt logic_quantification.pl

% --- 1. Categorical propositions in quantifier notation ---
translate(a, S, P, all(x, imp(S-x, P-x))).
translate(e, S, P, all(x, imp(S-x, not(P-x)))).
translate(i, S, P, some(x, and(S-x, P-x))).
translate(o, S, P, some(x, and(S-x, not(P-x)))).

% --- 2. Evaluation: model = domain(Ds) + list of Pred-[Individuals] ---
% Variables are bound in an environment Env = [Var=Individual, ...]
true_in(M, Env, Pred-V) :- !, memberchk(V=D, Env), M = model(_, Ext),
    memberchk(Pred-Ds, Ext), memberchk(D, Ds).
true_in(M, Env, not(F)) :- !, \+ true_in(M, Env, F).
true_in(M, Env, and(F, G)) :- !, true_in(M, Env, F), true_in(M, Env, G).
true_in(M, Env, or(F, G)) :- !, ( true_in(M, Env, F) -> true ; true_in(M, Env, G) ).
true_in(M, Env, imp(F, G)) :- !, ( true_in(M, Env, F) -> true_in(M, Env, G) ; true ).
true_in(M, Env, all(V, F)) :- !, M = model(Dom, _), forall(member(D, Dom), true_in(M, [V=D|Env], F)).
true_in(M, Env, some(V, F)) :- M = model(Dom, _), member(D, Dom), true_in(M, [V=D|Env], F), !.

% Textbook notation: (x) = for all x, (Ex) = there is an x, Hx = x is H
q(P-V, S) :- !, sub_atom(P, 0, 1, _, C), upcase_atom(C, U), format(atom(S), "~w~w", [U, V]).   % first letter
q(not(F), S) :- !, q(F, SF), format(atom(S), "~~~w", [SF]).
q(and(F, G), S) :- !, q(F, A), q(G, B), format(atom(S), "(~w & ~w)", [A, B]).
q(or(F, G), S) :- !, q(F, A), q(G, B), format(atom(S), "(~w v ~w)", [A, B]).
q(imp(F, G), S) :- !, q(F, A), q(G, B), format(atom(S), "(~w => ~w)", [A, B]).
q(all(V, F), S) :- !, q(F, A), format(atom(S), "(~w)~w", [V, A]).
q(some(V, F), S) :- q(F, A), format(atom(S), "(E~w)~w", [V, A]).

% --- 3. Counter-model search ---
preds(F, Ps) :- findall(P, pred(F, P), P0), sort(P0, Ps).
pred(P-_, P) :- !.
pred(F, P) :- compound(F), F =.. [_|As], member(A, As), compound(A), pred(A, P).

% every model over domain [1..N] for the predicates (each predicate any subset)
model_of_size(N, Ps, model(Dom, Ext)) :-
    numlist(1, N, Dom),
    maplist([P, P-Sub]>>subset_of(Dom, Sub), Ps, Ext).
subset_of([], []).
subset_of([X|Xs], [X|Ys]) :- subset_of(Xs, Ys).
subset_of([_|Xs], Ys) :- subset_of(Xs, Ys).

check_argument(Name, Premises, Concl) :-
    format("~n~w~n", [Name]),
    forall(member(P, Premises), ( q(P, SP), format("   premise:    ~w~n", [SP]) )),
    q(Concl, SC), format("   conclusion: ~w~n", [SC]),
    preds([Concl|Premises], Ps),
    (   between(1, 3, N), model_of_size(N, Ps, M),
        forall(member(P, Premises), true_in(M, [], P)),
        \+ true_in(M, [], Concl)
    ->  M = model(D, E),
        format("   INVALID: counter-model with domain ~w and extensions ~w~n", [D, E])
    ;   writeln('   No counter-model with up to 3 individuals (consistent with VALID).')
    ).

main :-
    writeln('Categorical propositions in quantification theory (Hx: x is human, Mx: x is mortal):'),
    forall(member(T, [a, e, i, o]),
           ( translate(T, human, mortal, F), upcase_atom(T, U),
             q(F, SF), format("   ~w: ~w~t~40|~w~n", [U, SF, F]) )),
    % Model: domain {socrates, plato, fido}
    M = model([socrates, plato, fido],
              [human-[socrates, plato], mortal-[socrates, plato, fido], dog-[fido]]),
    nl, writeln('Evaluated in the model D = {socrates, plato, fido}:'),
    forall(member(T, [a, e, i, o]),
           ( member(S-P, [human-mortal, mortal-human]),
             translate(T, S, P, F),
             ( true_in(M, [], F) -> V = true ; V = false ),
             q(F, SF), format("   ~w~t~40|~w~n", [SF, V]) )),
    % Validity / invalidity by models
    check_argument('Barbara: all M are P, all S are M, so all S are P',
                   [all(x, imp(m-x, p-x)), all(x, imp(s-x, m-x))], all(x, imp(s-x, p-x))),
    check_argument('Undistributed middle: all P are M, all S are M, so all S are P',
                   [all(x, imp(p-x, m-x)), all(x, imp(s-x, m-x))], all(x, imp(s-x, p-x))),
    check_argument('Something is F and something is G, so something is both F and G',
                   [some(x, f-x), some(x, g-x)], some(x, and(f-x, g-x))),
    check_argument('Existential import: all S are P, so some S are P',
                   [all(x, imp(s-x, p-x))], some(x, and(s-x, p-x))),
    check_argument('Universal instantiation + generalisation: all x (F and G), so all x F',
                   [all(x, and(f-x, g-x))], all(x, f-x)).
