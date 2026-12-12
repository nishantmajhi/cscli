% Course: CSC483 Decision Support System and Expert System
% Unit 3: Building Model-driven DSS - what-if analysis and goal seeking
% A profit model for a product: Profit = Units * (Price - VariableCost)
% - FixedCost. The DSS computes the base case, break-even point, a what-if
% table for different prices and volumes, and goal seeking (which price
% gives a target profit?) by bisection - like a spreadsheet's Goal Seek.
% Run: swipl -q -g main -t halt dss_what_if_analysis.pl

base(price, 500).
base(variable_cost, 300).
base(fixed_cost, 400000).
base(units, 3000).
% demand falls as price rises: units = a - b * price
demand(Price, Units) :- Units is max(0, 6000 - 6 * Price).

profit(Price, VC, FC, Units, P) :- P is Units * (Price - VC) - FC.

break_even(Price, VC, FC, Units) :- Units is ceiling(FC / (Price - VC)).

% Goal seek: find price in [Lo, Hi] with profit(price, demand(price)) = Target
goal_seek(Target, Lo, Hi, Price) :-
    base(variable_cost, VC), base(fixed_cost, FC),
    f(Lo, VC, FC, Target, FLo),
    bisect(Lo, Hi, FLo, VC, FC, Target, 0, Price).
f(P, VC, FC, T, F) :- demand(P, U), profit(P, VC, FC, U, Pr), F is Pr - T.
bisect(Lo, Hi, _, _, _, _, N, P) :- ( Hi - Lo < 0.01 ; N > 60 ), !, P is (Lo + Hi) / 2.
bisect(Lo, Hi, FLo, VC, FC, T, N, P) :-
    M is (Lo + Hi) / 2, f(M, VC, FC, T, FM), N1 is N + 1,
    (   FLo * FM =< 0 -> bisect(Lo, M, FLo, VC, FC, T, N1, P)
    ;   bisect(M, Hi, FM, VC, FC, T, N1, P) ).

% cell(X, Width): print X left-aligned in a column of the given width
cell(X, W) :- format(atom(A), "~w", [X]), atom_length(A, L), P is max(1, W - L),
    write(A), forall(between(1, P, _), write(' ')).
% rcell(X, Width): right-aligned
rcell(X, W) :- format(atom(A), "~w", [X]), atom_length(A, L), P is max(1, W - L),
    forall(between(1, P, _), write(' ')), write(A).

main :-
    base(price, Pr), base(variable_cost, VC), base(fixed_cost, FC), base(units, U),
    profit(Pr, VC, FC, U, P0),
    format("Base case: price ~w, variable cost ~w, fixed cost ~w, units ~w~n", [Pr, VC, FC, U]),
    format("  profit = ~w~n", [P0]),
    break_even(Pr, VC, FC, BE),
    BS is BE * Pr, format("  break-even volume = ~w units (sales Rs ~w)~n", [BE, BS]),
    nl, writeln('What-if table: profit for price (rows) x units sold (columns)'),
    Units = [2000, 3000, 4000, 5000],
    cell('', 8), forall(member(X, Units), rcell(X, 10)), nl,
    forall(member(Price, [400, 450, 500, 550, 600]),
           ( cell(Price, 8),
             forall(member(X, Units), ( profit(Price, VC, FC, X, P), rcell(P, 10) )),
             nl )),
    nl, writeln('With the demand curve units = 6000 - 6 x price:'),
    forall(member(Price, [400, 500, 600, 700, 800]),
           ( demand(Price, D), profit(Price, VC, FC, D, P),
             format("  price ~w -> units ~w -> profit ~w~n", [Price, D, P]) )),
    findall(P-Price, ( between(300, 1000, Price), demand(Price, D), profit(Price, VC, FC, D, P) ), All),
    max_member(BestP-BestPrice, All),
    format("Optimal integer price = ~w (profit ~w)~n", [BestPrice, BestP]),
    nl, writeln('Goal seek: what price (up to 650) gives a profit of Rs 300000?'),
    goal_seek(300000, 300, 650, GP), demand(GP, GD), profit(GP, VC, FC, GD, GPr),
    format("  price ~2f -> units ~1f -> profit ~0f~n", [GP, GD, GPr]).
