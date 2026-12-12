% Course: CSC380 Applied Logic
% Unit 3.2: Statement Forms - tautologous, self-contradictory, contingent
% Classifies each statement form by evaluating it on every row of its
% truth table, and shows a falsifying/satisfying row as evidence.
% Run: swipl -q -g main -t halt logic_tautology_check.pl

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
eval(~X, A, V) :- eval(X, A, VX), neg(VX, V).
eval(X & Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX-VY == t-t -> V = t ; V = f ).
eval(X v Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX-VY == f-f -> V = f ; V = t ).
eval(X => Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX-VY == t-f -> V = f ; V = t ).
eval(X <=> Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX == VY -> V = t ; V = f ).
neg(t, f). neg(f, t).

letters(F, Ls) :- findall(L, letter(F, L), L0), sort(L0, Ls).
letter(P, P) :- atom(P), !.
letter(F, L) :- F =.. [_|Args], member(A, Args), letter(A, L).

assignment([], []).
assignment([L|Ls], [L-V|A]) :- member(V, [t, f]), assignment(Ls, A).

tautology(F)     :- letters(F, Ls), \+ ( assignment(Ls, A), eval(F, A, f) ).
contradiction(F) :- letters(F, Ls), \+ ( assignment(Ls, A), eval(F, A, t) ).
satisfiable(F)   :- \+ contradiction(F).

classify(F0) :-
    fmt(F0, F), letters(F0, Ls),
    (   tautology(F0)
    ->  format("~w~t~45|TAUTOLOGY (true on every row)~n", [F])
    ;   contradiction(F0)
    ->  format("~w~t~45|CONTRADICTION (false on every row)~n", [F])
    ;   once(( assignment(Ls, A1), eval(F0, A1, t) )),
        once(( assignment(Ls, A2), eval(F0, A2, f) )),
        format("~w~t~45|CONTINGENT  true at ~w, false at ~w~n", [F, A1, A2])
    ).

main :-
    writeln('Classifying statement forms:'),
    maplist(classify,
            [ p v ~p,                          % excluded middle
              p & ~p,                          % non-contradiction violated
              p => p,
              p => q,
              (p => q) <=> (~q => ~p),         % contraposition
              (p => q) <=> (q => p),           % converse is not equivalent
              ((p => q) & p) => q,             % modus ponens as a statement
              ((p => q) & q) => p,             % affirming the consequent
              ~(p v q) <=> (~p & ~q),          % De Morgan
              (p & q) & ~(p v q),
              (p => (q => r)) <=> ((p & q) => r)  % exportation
            ]).
