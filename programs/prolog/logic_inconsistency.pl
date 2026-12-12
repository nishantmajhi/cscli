% Course: CSC380 Applied Logic
% Unit 3.3: Proof of Invalidity and Inconsistency
% A set of premises is inconsistent when no assignment makes them all true;
% from inconsistent premises any conclusion follows validly. Invalidity is
% proved by giving one assignment with true premises and false conclusion
% (the "shortened truth table" method searches for exactly that row).
% Run: swipl -q -g main -t halt logic_inconsistency.pl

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
fmt_list(Fs, S) :- maplist(fmt, Fs, Ss), atomic_list_concat(Ss, ',  ', S).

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

consistent(Ps, A) :- letters(Ps, Ls), assignment(Ls, A), forall(member(P, Ps), eval(P, A, t)).

check_set(Name, Ps) :-
    fmt_list(Ps, SP), format("~w: ~w~n", [Name, SP]),
    (   consistent(Ps, A)
    ->  format("   CONSISTENT - all true when ~w~n", [A])
    ;   writeln('   INCONSISTENT - no row makes all of them true')
    ).

% Proof of invalidity: find the assignment
invalidity(Ps, C) :-
    fmt_list(Ps, SP), fmt(C, SC), format("Argument ~w  /.:  ~w~n", [SP, SC]),
    (   letters([C|Ps], Ls), assignment(Ls, A),
        forall(member(P, Ps), eval(P, A, t)), eval(C, A, f)
    ->  format("   INVALID - premises true, conclusion false when ~w~n", [A])
    ;   (   \+ consistent(Ps, _)
        ->  writeln('   VALID (trivially: the premises are inconsistent)')
        ;   writeln('   VALID')
        )
    ).

main :-
    writeln('Consistency of premise sets:'),
    % "If the budget passes, taxes rise. If taxes rise, voters complain.
    %  The budget passes and voters do not complain."
    check_set('Budget', [b => t, t => c, b & ~c]),
    check_set('Weather', [r v s, r => w, ~w]),
    check_set('Contradictory pair', [p <=> q, p & ~q]),
    nl, writeln('Proof of invalidity / validity:'),
    invalidity([a => b, c => d, b v d], a v c),
    invalidity([(a v b) => (c & d), ~d], ~a),
    invalidity([b => t, t => c, b & ~c], moon_is_cheese).
