% Course: CSC380 Applied Logic
% Unit 4: Quantification Theory - proving validity by resolution
% Quantified premises are written in clause form (universal variables are
% Prolog variables, existentials become Skolem constants). The prover adds
% the negated conclusion and searches for the empty clause, using
% unification to instantiate the universal statements.
% Run: swipl -q -g main -t halt logic_resolution_prover.pl

% A literal is Atom or not(Atom); a clause is a list of literals.
complement(not(A), A) :- !.
complement(A, not(A)).

% resolve two clauses (after renaming variables apart)
resolvent(C1, C2, R) :-
    copy_term(C1, D1), copy_term(C2, D2),
    select(L1, D1, Rest1), complement(L1, L2),
    select(L2b, D2, Rest2), unify_with_occurs_check(L2, L2b),
    append(Rest1, Rest2, R0), sort(R0, R).

% Breadth-first saturation with a step limit; keep parents for the proof.
refute(Clauses0, Proof) :-
    findall(c(I, C, input), nth1(I, Clauses0, C), Cs),
    length(Clauses0, N),
    loop(Cs, N, 0, Proof).

loop(Cs, _, _, Proof) :- member(c(I, [], _), Cs), !, trace_proof(I, Cs, Proof).
loop(_, _, Steps, _) :- Steps > 300, !, fail.
loop(Cs, N, Steps, Proof) :-
    member(c(I, C1, _), Cs), member(c(J, C2, _), Cs), I < J,
    resolvent(C1, C2, R),
    \+ ( member(c(_, Old, _), Cs), Old =@= R ),
    length(R, Len), Len =< 3,
    !,
    N1 is N + 1, S1 is Steps + 1,
    append(Cs, [c(N1, R, from(I, J))], Cs1),
    loop(Cs1, N1, S1, Proof).

trace_proof(I, Cs, Steps) :-
    memberchk(c(I, C, How), Cs),
    (   How = from(A, B)
    ->  trace_proof(A, Cs, SA), trace_proof(B, Cs, SB),
        append(SA, SB, S0), append(S0, [I-C-How], S1), list_to_set(S1, Steps)
    ;   Steps = []
    ).

prove(Title, Premises, NegGoal) :-   % NegGoal: list of clauses
    format("~n~w~n", [Title]),
    append(Premises, NegGoal, All),
    forall(nth1(I, All, C), ( numbervars(C, 0, _, [singletons(true)]) -> format("  ~w. ~p~n", [I, C]) ; true )),
    (   refute(All, Proof)
    ->  writeln('  Resolution steps:'),
        forall(member(I-C-from(A, B), Proof),
               ( copy_term(C, C1), numbervars(C1, 0, _),
                 format("  ~w. ~p~t~46|from ~w, ~w~n", [I, C1, A, B]) )),
        writeln('  Empty clause reached: the argument is VALID.')
    ;   writeln('  No refutation found: the conclusion is not proved.')
    ).

main :-
    % All humans are mortal. Socrates is human. Therefore Socrates is mortal.
    prove('All humans are mortal; Socrates is human /.: Socrates is mortal',
          [[not(human(X)), mortal(X)], [human(socrates)]],
          [[not(mortal(socrates))]]),
    % No reptiles have fur. All snakes are reptiles. /.: No snakes have fur.
    % Negated conclusion "some snake has fur" gives two clauses with the
    % Skolem constant s1: snake(s1) and fur(s1).
    prove('No reptiles have fur; all snakes are reptiles /.: no snakes have fur',
          [[not(reptile(X1)), not(fur(X1))], [not(snake(Y1)), reptile(Y1)]],
          [[snake(s1)], [fur(s1)]]),
    % Every student who studies passes. Ram is a student. Ram studies.
    prove('Every student who studies passes; Ram is a student who studies /.: Ram passes',
          [[not(student(Z)), not(studies(Z)), passes(Z)], [student(ram)], [studies(ram)]],
          [[not(passes(ram))]]),
    % Invalid: All cats are animals; Tom is an animal /.: Tom is a cat
    prove('All cats are animals; Tom is an animal /.: Tom is a cat (invalid)',
          [[not(cat(W)), animal(W)], [animal(tom)]],
          [[not(cat(tom))]]).
