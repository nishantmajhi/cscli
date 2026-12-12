% Course: CSC380 Applied Logic
% Unit 3.2: Testing Validity of Arguments by using Truth Tables
% An argument is valid if no row makes every premise true and the
% conclusion false. The program tests the standard valid argument forms
% and the classic formal fallacies, printing the invalidating row(s).
% Run: swipl -q -g main -t halt logic_argument_validity.pl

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

% counterexample(Premises, Conclusion, Row): premises true, conclusion false
counterexample(Ps, C, A) :-
    letters([C|Ps], Ls),
    assignment(Ls, A),
    forall(member(P, Ps), eval(P, A, t)),
    eval(C, A, f).

test(Name, Ps, C) :-
    maplist(fmt, Ps, SPs), atomic_list_concat(SPs, ',  ', SP), fmt(C, SC),
    format("~w:~t~32|~w  /.:  ~w~n", [Name, SP, SC]),
    findall(A, counterexample(Ps, C, A), Rows),
    (   Rows == []
    ->  writeln('      VALID')
    ;   format("      INVALID, counterexample row(s): ~w~n", [Rows])
    ).

main :-
    writeln('Valid argument forms (rules of inference):'),
    test('Modus Ponens (M.P.)',        [p => q, p],            q),
    test('Modus Tollens (M.T.)',       [p => q, ~q],           ~p),
    test('Hypothetical Syllogism',     [p => q, q => r],       p => r),
    test('Disjunctive Syllogism',      [p v q, ~p],            q),
    test('Constructive Dilemma',       [(p => q) & (r => s), p v r], q v s),
    test('Absorption',                 [p => q],               p => (p & q)),
    test('Simplification',             [p & q],                p),
    test('Conjunction',                [p, q],                 p & q),
    test('Addition',                   [p],                    p v q),
    nl, writeln('Formal fallacies:'),
    test('Affirming the Consequent',   [p => q, q],            p),
    test('Denying the Antecedent',     [p => q, ~p],           ~q),
    test('Affirming a Disjunct',       [p v q, p],             ~q),
    nl, writeln('A longer argument:'),
    % If it rains the match is cancelled. If the match is cancelled we go
    % home. We did not go home. So it did not rain.
    test('Rain argument',              [r => c, c => h, ~h],   ~r).
