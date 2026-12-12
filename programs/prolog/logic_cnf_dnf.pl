% Course: CSC380 Applied Logic
% Unit 3.2: Statement Forms and Logical Equivalences - normal forms
% Converts formulas to Conjunctive Normal Form and Disjunctive Normal Form
% by the replacement rules: remove <=> and => (material equivalence and
% implication), push ~ inwards (De Morgan, double negation), then
% distribute. Also builds the full (canonical) DNF from the truth table.
% Run: swipl -q -g main -t halt logic_cnf_dnf.pl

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

% Step 1: eliminate <=> and =>
elim(P, P) :- atom(P), !.
elim(~X, ~Y) :- elim(X, Y).
elim(X & Y, A & B) :- elim(X, A), elim(Y, B).
elim(X v Y, A v B) :- elim(X, A), elim(Y, B).
elim(X => Y, ~A v B) :- elim(X, A), elim(Y, B).
elim(X <=> Y, (~A v B) & (~B v A)) :- elim(X, A), elim(Y, B).

% Step 2: negation normal form (negations only on letters)
nnf(P, P) :- atom(P), !.
nnf(~P, ~P) :- atom(P), !.
nnf(~ ~X, Y) :- !, nnf(X, Y).
nnf(~(X & Y), A v B) :- !, nnf(~X, A), nnf(~Y, B).
nnf(~(X v Y), A & B) :- !, nnf(~X, A), nnf(~Y, B).
nnf(X & Y, A & B) :- nnf(X, A), nnf(Y, B).
nnf(X v Y, A v B) :- nnf(X, A), nnf(Y, B).

% Step 3a: CNF - distribute v over &
cnf(F, C) :- elim(F, F1), nnf(F1, F2), dist_or(F2, C).
dist_or(X & Y, A & B) :- !, dist_or(X, A), dist_or(Y, B).
dist_or(X v Y, C) :- !, dist_or(X, A), dist_or(Y, B), or_cnf(A, B, C).
dist_or(L, L).
or_cnf(A1 & A2, B, C1 & C2) :- !, or_cnf(A1, B, C1), or_cnf(A2, B, C2).
or_cnf(A, B1 & B2, C1 & C2) :- !, or_cnf(A, B1, C1), or_cnf(A, B2, C2).
or_cnf(A, B, A v B).

% Step 3b: DNF - distribute & over v
dnf(F, D) :- elim(F, F1), nnf(F1, F2), dist_and(F2, D).
dist_and(X v Y, A v B) :- !, dist_and(X, A), dist_and(Y, B).
dist_and(X & Y, D) :- !, dist_and(X, A), dist_and(Y, B), and_dnf(A, B, D).
dist_and(L, L).
and_dnf(A1 v A2, B, D1 v D2) :- !, and_dnf(A1, B, D1), and_dnf(A2, B, D2).
and_dnf(A, B1 v B2, D1 v D2) :- !, and_dnf(A, B1, D1), and_dnf(A, B2, D2).
and_dnf(A, B, A & B).

% ---- Canonical DNF from the truth table (one minterm per true row) ----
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

canonical_dnf(F, D) :-
    letters(F, Ls),
    findall(M, ( assignment(Ls, A), eval(F, A, t), minterm(A, M) ), Ms),
    ( Ms == [] -> D = false ; join(v, Ms, D) ).
minterm(A, M) :- findall(L, ( member(P-V, A), ( V == t -> L = P ; L = ~P ) ), Ls), join(&, Ls, M).
% join(Op, [a,b,c], T): T = (a Op b) Op c
join(Op, [X|Xs], T) :- foldl([Y, A0, A]>>(A =.. [Op, A0, Y]), Xs, X, T).

% Flatten a CNF/DNF into a list of lists, drop clauses that contain both
% p and ~p (always true in CNF, always false in DNF), and remove duplicates.
flat(Op, F, L) :- F =.. [Op, X, Y], !, flat(Op, X, A), flat(Op, Y, B), append(A, B, L).
flat(_, F, [F]).
simplify(Outer, Inner, F, Groups) :-
    flat(Outer, F, Cs),
    findall(G, ( member(C, Cs), flat(Inner, C, G0), sort_literals(G0, G),
                 \+ ( member(X, G), memberchk(~X, G) ) ), Gs0),
    sort(Gs0, Groups).
% order literals by their letter: p, ~q, r ...
sort_literals(Ls, Sorted) :-
    findall(K-L, ( member(L, Ls), ( L = ~K -> true ; K = L ) ), KLs),
    sort(0, @<, KLs, U), msort(U, S), pairs_values(S, Sorted).
show_groups(Outer, Inner, Groups) :-
    findall(S, ( member(G, Groups), join(Inner, G, T), fmt(T, S0),
                 ( G = [_] -> S = S0 ; format(atom(S), "(~w)", [S0]) ) ), Ss),
    format(atom(Sep), " ~w ", [Outer]),
    atomic_list_concat(Ss, Sep, Out), writeln(Out).

show(F) :-
    cnf(F, C), dnf(F, D), canonical_dnf(F, CD),
    fmt(F, SF), format("~nFormula:        ~w~n", [SF]),
    fmt(C, SC), format("CNF (raw):      ~w~n", [SC]),
    simplify(&, v, C, CG), write('CNF simplified: '), show_groups(&, v, CG),
    fmt(D, SD), format("DNF (raw):      ~w~n", [SD]),
    simplify(v, &, D, DG), write('DNF simplified: '), show_groups(v, &, DG),
    write('Canonical DNF:  '),
    ( CD == false -> writeln(false) ; simplify(v, &, CD, CDG), show_groups(v, &, CDG) ).

main :-
    show(p => q),
    show(p <=> q),
    show(~(p & (q v r))),
    show((p v q) & (p => r)),
    show((p & q) v (r & s)).
