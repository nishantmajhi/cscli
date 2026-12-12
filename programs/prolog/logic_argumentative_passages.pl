% Course: CSC380 Applied Logic
% Lab: Represent complex argumentative passages using symbolic logic and
% generate proper inferences to reach the conclusion (Units 1.2 and 3).
% Each passage is given in English with a dictionary of statement letters,
% its premises in symbols, and a claimed conclusion. The program checks
% validity by truth table and lists what else follows from the premises.
% Run: swipl -q -g main -t halt logic_argumentative_passages.pl

:- op(200, fy,  ~).
:- op(400, yfx, &).
:- op(500, yfx, v).
:- op(600, xfy, =>).
:- op(700, xfy, <=>).

% fmt(Formula, Atom): readable text, e.g. (p & q) v ~r
fmt(P, P) :- atom(P), !.
fmt(~X, S) :- !, fmt_arg(~, right, X, SX), atom_concat('~', SX, S).
fmt(F, S) :- F =.. [Op, X, Y], fmt_arg(Op, left, X, SX), fmt_arg(Op, right, Y, SY),
    format(atom(S), "~w ~w ~w", [SX, Op, SY]).
% Brackets around a binary subformula, except a left operand of the same
% & or v (they group to the left, so p & q & r means (p & q) & r).
fmt_arg(Op, Side, X, S) :-
    fmt(X, S0),
    (   compound(X), X \= ~(_),
        \+ ( Side == left, functor(X, Op, 2), memberchk(Op, [&, v]) )
    ->  format(atom(S), "(~w)", [S0])
    ;   S = S0
    ).

eval(P, A, V) :- atom(P), !, memberchk(P-V, A).
eval(~X, A, V) :- eval(X, A, VX), ( VX == t -> V = f ; V = t ).
eval(X & Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX-VY == t-t -> V = t ; V = f ).
eval(X v Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX-VY == f-f -> V = f ; V = t ).
eval(X => Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX-VY == t-f -> V = f ; V = t ).
eval(X <=> Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX == VY -> V = t ; V = f ).
letters(F, Ls) :- findall(L, letter(F, L), L0), sort(L0, Ls).
letter(P, P) :- atom(P), !.
letter(F, L) :- F =.. [_|Args], member(A, Args), letter(A, L).
assignment([], []).
assignment([L|Ls], [L-V|A]) :- member(V, [t, f]), assignment(Ls, A).

entails(Ps, C) :- letters([C|Ps], Ls),
    \+ ( assignment(Ls, A), forall(member(P, Ps), eval(P, A, t)), eval(C, A, f) ).

% passage(Id, Text, Dictionary, Premises, ClaimedConclusion)
passage(1,
  'If the government raises taxes, inflation will fall. If inflation falls, \c
interest rates will drop. Interest rates did not drop. Hence the government \c
did not raise taxes.',
  [t-'the government raises taxes', i-'inflation falls', r-'interest rates drop'],
  [t => i, i => r, ~r], ~t).
passage(2,
  'Either the butler or the gardener committed the crime. If the butler did it, \c
the knife would be in the kitchen. The knife is not in the kitchen. So the \c
gardener did it, and the butler is innocent.',
  [b-'the butler did it', g-'the gardener did it', k-'the knife is in the kitchen'],
  [b v g, b => k, ~k], g & ~b).
passage(3,
  'If Sita studies she will pass, and if she passes she will get a scholarship. \c
She got a scholarship. Therefore she studied.',
  [s-'Sita studies', p-'Sita passes', c-'Sita gets a scholarship'],
  [s => p, p => c, c], s).
passage(4,
  'The program terminates if and only if the loop counter decreases. If the \c
input is valid then the counter decreases. Either the input is valid or an \c
error is reported. No error was reported. So the program terminates.',
  [t-'the program terminates', d-'the counter decreases', a-'the input is valid',
   e-'an error is reported'],
  [t <=> d, a => d, a v e, ~e], t).

analyse(Id) :-
    passage(Id, Text, Dict, Ps, C),
    format("~n--- Passage ~w ---~n~w~n", [Id, Text]),
    writeln('Dictionary:'),
    forall(member(L-M, Dict), format("   ~w : ~w~n", [L, M])),
    writeln('Symbolic form:'),
    forall(nth1(I, Ps, P), ( fmt(P, SP), format("   P~w. ~w~n", [I, SP]) )),
    fmt(C, SC), format("   /.: ~w~n", [SC]),
    (   entails(Ps, C)
    ->  writeln('Verdict: VALID - the conclusion follows.')
    ;   letters([C|Ps], Ls), once(( assignment(Ls, A), forall(member(P, Ps), eval(P, A, t)), eval(C, A, f) )),
        format("Verdict: INVALID - counterexample ~w~n", [A])
    ),
    % What does follow? test each letter and its negation
    findall(X, ( member(L-_, Dict), member(X, [L, ~L]), entails(Ps, X) ), Follows),
    maplist(fmt, Follows, SF), atomic_list_concat(SF, ', ', SFA),
    format("Single facts that do follow from the premises: ~w~n", [SFA]),
    forall(( member(X, Follows), atom(X) ; member(~X0, Follows), X = ~X0 ),
           ( lookup(X, Dict, Eng), format("   therefore: ~w~n", [Eng]) )).

lookup(~L, Dict, E) :- !, memberchk(L-M, Dict), format(atom(E), "it is not the case that ~w", [M]).
lookup(L, Dict, M) :- memberchk(L-M, Dict).

main :- forall(passage(Id, _, _, _, _), analyse(Id)).
