% Course: CSC380 Applied Logic
% Unit 3.2-3.3: Logical Equivalences and the Rules of Replacement
% Two statement forms are logically equivalent when their biconditional is
% a tautology (same truth value on every row). This program verifies the
% ten replacement rules of Copi and shows a non-equivalence with a
% distinguishing row.
% Run: swipl -q -g main -t halt logic_logical_equivalence.pl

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

% equivalent(F, G, CounterRow)
equivalent(F, G) :-
    letters(F & G, Ls),
    \+ ( assignment(Ls, A), eval(F, A, V1), eval(G, A, V2), V1 \== V2 ).

check(Name, F, G) :-
    fmt(F, SF), fmt(G, SG),
    (   equivalent(F, G)
    ->  format("~w~t~22|~w  ==  ~w   [equivalent]~n", [Name, SF, SG])
    ;   letters(F & G, Ls),
        once(( assignment(Ls, A), eval(F, A, V1), eval(G, A, V2), V1 \== V2 )),
        format("~w~t~22|~w  =/=  ~w  [NOT equivalent: at ~w they are ~w and ~w]~n",
               [Name, SF, SG, A, V1, V2])
    ).

main :-
    writeln('Rules of Replacement (Copi):'),
    check('De Morgan 1',     ~(p & q),       ~p v ~q),
    check('De Morgan 2',     ~(p v q),       ~p & ~q),
    check('Commutation',     p v q,          q v p),
    check('Association',     p & (q & r),    (p & q) & r),
    check('Distribution 1',  p & (q v r),    (p & q) v (p & r)),
    check('Distribution 2',  p v (q & r),    (p v q) & (p v r)),
    check('Double Negation', p,              ~ ~p),
    check('Transposition',   p => q,         ~q => ~p),
    check('Material Impl.',  p => q,         ~p v q),
    check('Material Equiv.', p <=> q,        (p => q) & (q => p)),
    check('Material Equiv.2',p <=> q,        (p & q) v (~p & ~q)),
    check('Exportation',     (p & q) => r,   p => (q => r)),
    check('Tautology',       p,              p v p),
    nl, writeln('Common mistakes:'),
    check('Converse',        p => q,         q => p),
    check('Inverse',         p => q,         ~p => ~q),
    check('Wrong De Morgan', ~(p & q),       ~p & ~q).
