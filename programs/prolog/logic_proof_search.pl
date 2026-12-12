% Course: CSC380 Applied Logic
% Unit 3.3: Formal Proof of Validity - generating proofs automatically
% Starting from the premises, repeatedly apply the rules of inference
% (M.P., M.T., H.S., D.S., Simp., Conj. and D.N.) to derive new lines,
% breadth-first, until the conclusion appears. Then print only the lines
% the final conclusion depends on, as a numbered formal proof.
% Run: swipl -q -g main -t halt logic_proof_search.pl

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

% Rules restricted so they never invent new formulas out of nothing
% (no Addition / Conjunction of arbitrary lines), which keeps search finite.
rule('M.P.',  [P => Q, P], Q).
rule('M.T.',  [P => Q, ~Q], ~P).
rule('M.T.',  [P => ~Q, Q], ~P).
rule('H.S.',  [P => Q, Q => R], P => R).
rule('D.S.',  [P v Q, ~P], Q).
rule('D.S.',  [P v Q, ~Q], P).
rule('D.S.',  [~P v Q, P], Q).
rule('Simp.', [P & _], P).
rule('Simp.', [_ & Q], Q).
rule('D.N.',  [~ ~P], P).
rule('C.D.',  [(P => Q) & (R => S), P v R], Q v S).

% A derived line: d(Id, Formula, Rule, ParentIds)
prove(Premises, Goal) :-
    findall(d(I, P, 'Premise', []), nth1(I, Premises, P), Lines0),
    length(Premises, N),
    saturate(Lines0, N, Goal, 1, Lines),
    member(d(G, F, _, _), Lines), F =@= Goal, !,
    used(G, Lines, Used0), sort(Used0, Used),
    print_proof(Used, Lines, Goal).

saturate(Lines, _, Goal, _, Lines) :- member(d(_, F, _, _), Lines), F =@= Goal, !.
saturate(_, _, _, Round, _) :- Round > 6, !, fail.
saturate(Lines, N, Goal, Round, Out) :-
    findall(F-R-Ids,
            ( rule(R, Pat, F),
              match_all(Pat, Lines, Ids),
              \+ ( member(d(_, F2, _, _), Lines), F2 =@= F ) ),
            New0),
    dedupe(New0, New),
    New \== [],
    number_new(New, N, N1, NewLines),
    append(Lines, NewLines, Lines1),
    R1 is Round + 1,
    saturate(Lines1, N1, Goal, R1, Out).

match_all([], _, []).
match_all([P|Ps], Lines, [I|Is]) :- member(d(I, P0, _, _), Lines), copy_term(P0, P1), P = P1,
    match_all(Ps, Lines, Is).

dedupe([], []).
dedupe([F-R-I|T], [F-R-I|T2]) :- exclude([G-_-_]>>(G =@= F), T, T1), dedupe(T1, T2).

number_new([], N, N, []).
number_new([F-R-Ids|T], N0, N, [d(N1, F, R, Ids)|Ls]) :- N1 is N0 + 1, number_new(T, N1, N, Ls).

used(I, Lines, [I|Us]) :- memberchk(d(I, _, _, Ps), Lines), maplist([P, U]>>used(P, Lines, U), Ps, Uss), append(Uss, Us).

print_proof(Used, Lines, Goal) :-
    fmt(Goal, SG), format("  conclusion: ~w~n", [SG]),
    foldl([I, M0, M]>>( memberchk(d(I, F, R, Ps), Lines), length(M0, K), N is K + 1,
                        maplist([P, Q]>>memberchk(P-Q, M0), Ps, Qs),
                        ( Qs == [] -> J = R ; atomic_list_concat(Qs, ',', QA), format(atom(J), "~w ~w", [QA, R]) ),
                        fmt(F, SF), format("  ~w.~t~6|~w~t~32|~w~n", [N, SF, J]),
                        append(M0, [I-N], M) ), Used, [], _).

demo(Premises, Goal) :-
    fmt_list(Premises, SP), format("~nPremises: ~w~n", [SP]),
    ( prove(Premises, Goal) -> true ; fmt(Goal, SG), format("  could not derive ~w (no proof within 6 rounds)~n", [SG]) ).

main :-
    demo([a => b, b => c, a], c),
    demo([(a => b) & (c => d), ~b & ~d, a v c], e),          % not derivable
    demo([p => q, ~q, p v r, r => s], s),
    demo([(a & b) => c, a & b, c => ~d, d v e], e),
    demo([(p => q) & (r => s), p v r, ~q], s).
