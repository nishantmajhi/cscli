% Course: CSC483 Decision Support System and Expert System
% Unit 3: Building Model-driven DSS - optimisation model (product mix)
% Maximise profit 40x + 30y for chairs (x) and tables (y) subject to
% carpentry hours 2x + y =< 100, finishing hours x + y =< 80, and demand
% x =< 40. A two-variable LP is solved by checking every corner point of
% the feasible region (intersections of constraint lines), and the
% integer optimum is confirmed by enumeration.
% Run: swipl -q -g main -t halt dss_product_mix_optimization.pl

% constraint(Name, A, B, C): A*x + B*y =< C
constraint(carpentry, 2, 1, 100).
constraint(finishing, 1, 1, 80).
constraint(demand_x,  1, 0, 40).
constraint(x_nonneg, -1, 0, 0).
constraint(y_nonneg,  0, -1, 0).
profit(X, Y, P) :- P is 40 * X + 30 * Y.

feasible(X, Y) :- forall(constraint(_, A, B, C), A * X + B * Y =< C + 1.0e-9).

% Corner points: solve each pair of constraint lines (Cramer's rule)
corner(N1-N2, X, Y) :-
    constraint(N1, A1, B1, C1), constraint(N2, A2, B2, C2), N1 @< N2,
    D is A1 * B2 - A2 * B1, D =\= 0,
    X is (C1 * B2 - C2 * B1) / D, Y is (A1 * C2 - A2 * C1) / D,
    feasible(X, Y).

main :-
    writeln('Maximise 40x + 30y subject to:'),
    forall(constraint(N, A, B, C), format("  ~w: ~w x + ~w y =< ~w~n", [N, A, B, C])),
    writeln('Feasible corner points:'),
    findall(P-(X,Y), ( corner(Pair, X, Y), profit(X, Y, P),
                       format("  ~w~t~26|x = ~1f, y = ~1f, profit = ~1f~n", [Pair, X, Y, P]) ), Cs),
    max_member(Best-(BX,BY), Cs),
    format("Optimal plan: ~1f chairs and ~1f tables, profit Rs ~1f~n", [BX, BY, Best]),
    findall(P-(X,Y), ( between(0, 100, X), between(0, 100, Y), feasible(X, Y), profit(X, Y, P) ), All),
    max_member(IP-(IX,IY), All),
    format("Integer check by enumeration: x = ~w, y = ~w, profit ~w~n", [IX, IY, IP]),
    % Shadow price: one more finishing hour
    writeln('What-if: one extra finishing hour (81):'),
    findall(P2, ( between(0, 100, X), between(0, 100, Y), 2*X + Y =< 100, X + Y =< 81, X =< 40,
                  profit(X, Y, P2) ), Ps), max_list(Ps, MP),
    SP is MP - IP,
    format("  best integer profit becomes ~w (shadow price of finishing = Rs ~w per hour)~n", [MP, SP]).
