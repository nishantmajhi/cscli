% Course: CSC483 Decision Support System and Expert System
% Unit 3: Building Data-driven DSS - OLAP style queries over sales facts
% A small fact table (the "data warehouse") with dimensions region,
% product, quarter. The DSS answers manager queries: totals, roll-up,
% drill-down, slice, top-N ranking, growth and exception reporting.
% Run: swipl -q -g main -t halt dss_data_driven_queries.pl

% sale(Region, Product, Quarter, Units, Revenue)
sale(kathmandu, laptop, q1, 120, 9600).   sale(kathmandu, laptop, q2, 150, 12000).
sale(kathmandu, phone,  q1, 300, 6000).   sale(kathmandu, phone,  q2, 280, 5600).
sale(pokhara,   laptop, q1, 60,  4800).   sale(pokhara,   laptop, q2, 90,  7200).
sale(pokhara,   phone,  q1, 150, 3000).   sale(pokhara,   phone,  q2, 210, 4200).
sale(biratnagar, laptop, q1, 40, 3200).   sale(biratnagar, laptop, q2, 30, 2400).
sale(biratnagar, phone,  q1, 100, 2000).  sale(biratnagar, phone,  q2, 140, 2800).
target(kathmandu, 16000). target(pokhara, 10000). target(biratnagar, 6000).

% group_sum(KeyTemplate, Goal, Value, Result): SQL-like GROUP BY ... SUM
group_sum(K, Goal, V, Pairs) :-
    findall(K-V, Goal, L0), keysort(L0, L),
    group_pairs_by_key(L, G),
    findall(Key-S, ( member(Key-Vs, G), sum_list(Vs, S) ), Pairs).

print_pairs(Title, Pairs) :-
    format("~w~n", [Title]),
    forall(member(K-V, Pairs), format("  ~w~t~30|~w~n", [K, V])).

main :-
    aggregate_all(sum(R), sale(_, _, _, _, R), Total),
    format("Total revenue: ~w (thousand Rs)~n~n", [Total]),
    group_sum(Reg, sale(Reg, _, _, _, R1), R1, ByRegion),
    print_pairs('Roll-up: revenue by region', ByRegion),
    group_sum(Reg2-Q, sale(Reg2, _, Q, _, R2), R2, ByRegQ),
    print_pairs('Drill-down: revenue by region and quarter', ByRegQ),
    group_sum(P, sale(_, P, q2, _, R3), R3, Slice),
    print_pairs('Slice (quarter = q2): revenue by product', Slice),
    sort(2, @>=, ByRegion, Ranked), Ranked = [Top-TV|_],
    format("Top region: ~w with ~w~n~n", [Top, TV]),
    writeln('Growth q1 -> q2 by region and product:'),
    forall(( sale(Rg, Pd, q1, _, A), sale(Rg, Pd, q2, _, B) ),
           ( G is (B - A) * 100 / A, format("  ~w ~w~t~30|~1f%~n", [Rg, Pd, G]) )),
    nl, writeln('Exception report: regions whose q2 revenue missed target'),
    forall(target(Rg, T),
           ( aggregate_all(sum(X), sale(Rg, _, q2, _, X), S),
             ( S < T -> D is T - S, format("  ~w: ~w below target ~w (short by ~w)~n", [Rg, S, T, D]) ; true ) )).
