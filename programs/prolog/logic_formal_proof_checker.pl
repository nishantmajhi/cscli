% Course: CSC380 Applied Logic
% Unit 3.3: Valid Argument Forms, Formal Proof of Validity, Replacement Rules
% Checks a formal (Copi-style) proof line by line. Each line names a rule
% of inference or replacement and the earlier lines it uses; the checker
% accepts the line only if the rule really yields that formula.
% Run: swipl -q -g main -t halt logic_formal_proof_checker.pl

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

% ---- Nine rules of inference: infer(Rule, Premises, Conclusion) ----
infer(mp,   [P => Q, P], Q).                              % Modus Ponens
infer(mt,   [P => Q, ~Q], ~P).                            % Modus Tollens
infer(hs,   [P => Q, Q => R], P => R).                    % Hypothetical Syllogism
infer(ds,   [P v Q, ~P], Q).                              % Disjunctive Syllogism
infer(ds,   [P v Q, ~Q], P).
infer(cd,   [(P => Q) & (R => S), P v R], Q v S).         % Constructive Dilemma
infer(abs,  [P => Q], P => (P & Q)).                      % Absorption
infer(simp, [P & _], P).                                  % Simplification
infer(simp, [_ & Q], Q).
infer(conj, [P, Q], P & Q).                               % Conjunction
infer(add,  [P], P v _).                                  % Addition

% ---- Replacement rules: equivalent forms, usable on whole lines ----
equiv(dn,    P, ~ ~P).                                    % Double Negation
equiv(com,   P v Q, Q v P).                               % Commutation
equiv(com,   P & Q, Q & P).
equiv(dem,   ~(P & Q), ~P v ~Q).                          % De Morgan
equiv(dem,   ~(P v Q), ~P & ~Q).
equiv(trans, P => Q, ~Q => ~P).                           % Transposition
equiv(impl,  P => Q, ~P v Q).                             % Material Implication
equiv(exp,   (P & Q) => R, P => (Q => R)).                % Exportation
equiv(dist,  P & (Q v R), (P & Q) v (P & R)).             % Distribution
equiv(dist,  P v (Q & R), (P v Q) & (P v R)).
equiv(assoc, P v (Q v R), (P v Q) v R).                   % Association
equiv(assoc, P & (Q & R), (P & Q) & R).
equiv(equiv, P <=> Q, (P => Q) & (Q => P)).               % Material Equivalence
equiv(taut,  P, P v P).                                   % Tautology
equiv(taut,  P, P & P).

% replace(Rule, F, G): G is F with ONE subformula rewritten by Rule (either way)
replace(R, F, G) :- ( equiv(R, F, G) ; equiv(R, G, F) ).
replace(R, F, G) :- compound(F), F =.. [Op|As], compound(G), G =.. [Op|Bs],
    length(As, N), length(Bs, N),
    nth0(I, As, A, Rest), nth0(I, Bs, B, Rest), A \== B,
    replace(R, A, B).

% line(Number, Formula, Justification)
%   premise | Rule-[LineNumbers]
check_proof(Name, Lines, Conclusion) :-
    format("~n~w~n", [Name]),
    check_lines(Lines, [], ok, Status),
    last(Lines, line(_, Last, _)),
    (   Status == ok, Last =@= Conclusion
    ->  fmt(Conclusion, SC), format("  PROOF CORRECT: ~w is established.~n", [SC])
    ;   writeln('  PROOF REJECTED.')
    ).

check_lines([], _, S, S).
check_lines([line(N, F, J)|Ls], Done, S0, S) :-
    (   justified(F, J, Done) -> Mark = 'ok', S1 = S0
    ;   Mark = 'ERROR - rule does not give this line', S1 = bad
    ),
    fmt(F, SF), format("  ~w.~t~6|~w~t~34|~w~t~52|~w~n", [N, SF, J, Mark]),
    check_lines(Ls, [N-F|Done], S1, S).

justified(_, premise, _).
justified(F, Rule-Refs, Done) :-
    maplist([R, P]>>memberchk(R-P, Done), Refs, Ps),
    (   infer(Rule, Ps, F0), F0 =@= F -> true      % rule of inference
    ;   infer(Rule, Ps, F)             -> true      % e.g. Addition fills in Q
    ;   Ps = [P], replace(Rule, P, F)               % rule of replacement
    ).

main :-
    % Copi exercise: A => B, B => C, ~C  /.: ~A
    check_proof('Proof 1:  A => B, B => C, ~C  /.:  ~A',
      [ line(1, a => b, premise),
        line(2, b => c, premise),
        line(3, ~c, premise),
        line(4, a => c, hs-[1, 2]),
        line(5, ~a, mt-[4, 3]) ], ~a),
    % (A v B) => C, A  /.: C
    check_proof('Proof 2:  (A v B) => C, A  /.:  C',
      [ line(1, (a v b) => c, premise),
        line(2, a, premise),
        line(3, a v b, add-[2]),
        line(4, c, mp-[1, 3]) ], c),
    % ~(A & B), A  /.: ~B   (uses De Morgan and Double Negation)
    check_proof('Proof 3:  ~(A & B), A  /.:  ~B',
      [ line(1, ~(a & b), premise),
        line(2, a, premise),
        line(3, ~a v ~b, dem-[1]),
        line(4, ~ ~a, dn-[2]),
        line(5, ~b, ds-[3, 4]) ], ~b),
    % A student's wrong proof: affirming the consequent is not M.P.
    check_proof('Proof 4 (faulty):  A => B, B  /.:  A',
      [ line(1, a => b, premise),
        line(2, b, premise),
        line(3, a, mp-[1, 2]) ], a).
