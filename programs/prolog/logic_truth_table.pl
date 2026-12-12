% Course: CSC380 Applied Logic
% Unit 3.1: Symbolic Logic - conjunction, disjunction, negation, material
% implication and material equivalence.
% Prints the full truth table of any formula built from statement letters
% with the connectives ~ (not), & (and), v (or), => (implies), <=> (iff).
% Run: swipl -q -g main -t halt logic_truth_table.pl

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

% eval(Formula, Assignment, Value) - Assignment is a list Letter-t/f
eval(P, A, V) :- atom(P), !, memberchk(P-V, A).
eval(~X, A, V) :- eval(X, A, VX), ( VX == t -> V = f ; V = t ).
eval(X & Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX-VY == t-t -> V = t ; V = f ).
eval(X v Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX-VY == f-f -> V = f ; V = t ).
eval(X => Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX-VY == t-f -> V = f ; V = t ).
eval(X <=> Y, A, V) :- eval(X, A, VX), eval(Y, A, VY), ( VX == VY -> V = t ; V = f ).

% Statement letters in a formula, sorted
letters(F, Ls) :- findall(L, letter(F, L), L0), sort(L0, Ls).
letter(P, P) :- atom(P), !.
letter(F, L) :- F =.. [_|Args], member(A, Args), letter(A, L).

% Every assignment of t/f to the letters (rows in textbook order: T first)
assignment([], []).
assignment([L|Ls], [L-V|A]) :- member(V, [t, f]), assignment(Ls, A).

% Immediate subformulas, so the table shows intermediate columns too
subformulas(F, Subs) :- findall(S, sub(F, S), S0), list_to_set(S0, S1),
    exclude(atom, S1, Subs).
sub(F, S) :- compound(F), F =.. [_|Args], member(A, Args), sub(A, S).
sub(F, F).

truth_table(F) :-
    letters(F, Ls), subformulas(F, Cols),
    fmt(F, SF), format("~nTruth table for  ~w~n", [SF]),
    forall(member(L, Ls), format("~w ", [L])), write('| '),
    forall(member(C, Cols), ( fmt(C, SC), format("~w  ", [SC]) )), nl,
    forall(assignment(Ls, A),
           ( forall(member(_-V, A), ( upcase_atom(V, U), format("~w ", [U]) )),
             write('| '),
             forall(member(C, Cols),
                    ( eval(C, A, V), upcase_atom(V, U), fmt(C, CA),
                      atom_length(CA, W), write(U),
                      Pad is W + 1, forall(between(1, Pad, _), write(' ')) )),
             nl )).

main :-
    writeln('Connectives: ~ not, & and, v or, => implies, <=> iff'),
    truth_table(~p),
    truth_table(p & q),
    truth_table(p v q),
    truth_table(p => q),
    truth_table(p <=> q),
    truth_table((p => q) & (q => r) => (p => r)),
    truth_table(~(p & q) <=> ~p v ~q).
