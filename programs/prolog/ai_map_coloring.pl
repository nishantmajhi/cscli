% Course: CSC266 Artificial Intelligence
% Unit 3.6: Constraint Satisfaction Problems - Map colouring
% Colour the map of Australia (R&N) with 3 colours so that neighbouring
% states differ. Shown two ways: generate-and-test style backtracking, and
% backtracking that checks constraints as soon as each variable is assigned.
% Run: swipl -q -g main -t halt ai_map_coloring.pl

colour(red). colour(green). colour(blue).

adjacent(wa, nt). adjacent(wa, sa). adjacent(nt, sa). adjacent(nt, q).
adjacent(sa, q).  adjacent(sa, nsw). adjacent(sa, v). adjacent(q, nsw).
adjacent(nsw, v).
regions([wa, nt, sa, q, nsw, v, t]).

% --- 1. Simple formulation: one variable per state ---
australia(WA, NT, SA, Q, NSW, V, T) :-
    colour(WA), colour(NT), colour(SA), colour(Q),
    colour(NSW), colour(V), colour(T),
    WA \= NT, WA \= SA, NT \= SA, NT \= Q, SA \= Q,
    SA \= NSW, SA \= V, Q \= NSW, NSW \= V.

% --- 2. General backtracking with early constraint checking ---
% Assignment is a list Region-Colour.
colour_map([], A, A).
colour_map([R|Rs], A0, A) :-
    colour(C),
    \+ ( member(R2-C, A0), ( adjacent(R, R2) ; adjacent(R2, R) ) ),
    colour_map(Rs, [R-C|A0], A).

main :-
    australia(WA, NT, SA, Q, NSW, V, T), !,
    writeln('Generate and test:'),
    format("  WA=~w NT=~w SA=~w Q=~w NSW=~w V=~w T=~w~n", [WA, NT, SA, Q, NSW, V, T]),
    writeln('Backtracking with constraint check on each assignment:'),
    regions(Rs),
    colour_map(Rs, [], A), !,
    reverse(A, A1),
    forall(member(R-C, A1), format("  ~w~t~8|= ~w~n", [R, C])),
    aggregate_all(count, colour_map(Rs, [], _), N),
    format("Total number of valid 3-colourings: ~w~n", [N]).
