% Course: CSC266 Artificial Intelligence
% Unit 3.1: Problem formulation - Missionaries and Cannibals
% Three missionaries and three cannibals must cross a river in a boat for
% two. Cannibals may never outnumber missionaries on either bank.
% State = state(MissLeft, CannLeft, BoatSide). Solved with BFS.
% Run: swipl -q -g main -t halt ai_missionaries_cannibals.pl

% Possible boat loads: (missionaries, cannibals)
load(1, 0). load(2, 0). load(0, 1). load(0, 2). load(1, 1).

safe(M, C) :-
    ( M =:= 0 ; M >= C ),                 % left bank
    MR is 3 - M, CR is 3 - C,
    ( MR =:= 0 ; MR >= CR ).              % right bank

move(state(M, C, left), carry(DM, DC, '->'), state(M1, C1, right)) :-
    load(DM, DC), M1 is M - DM, C1 is C - DC,
    M1 >= 0, C1 >= 0, safe(M1, C1).
move(state(M, C, right), carry(DM, DC, '<-'), state(M1, C1, left)) :-
    load(DM, DC), M1 is M + DM, C1 is C + DC,
    M1 =< 3, C1 =< 3, safe(M1, C1).

bfs([[S|P]|_], Goal, _, [S|P]) :- S = Goal - _, !.
bfs([[S-A|P]|Q], Goal, Seen, Sol) :-
    findall([N-Act, S-A|P], ( move(S, Act, N), \+ memberchk(N, Seen) ), Kids),
    findall(N, member([N-_|_], Kids), Ns), append(Seen, Ns, Seen1),
    append(Q, Kids, Q1),
    bfs(Q1, Goal, Seen1, Sol).

show(state(M, C, B)-Act) :-
    MR is 3 - M, CR is 3 - C,
    ( Act = carry(DM, DC, Dir) -> format("  boat ~w carries ~wM ~wC", [Dir, DM, DC])
    ; format("  start            ") ),
    format("~t~30|left: ~wM ~wC | right: ~wM ~wC | boat on ~w~n", [M, C, MR, CR, B]).

main :-
    writeln('Missionaries and cannibals (3 each, boat holds 2):'),
    bfs([[state(3, 3, left)-start]], state(0, 0, right), [state(3, 3, left)], Rev),
    reverse(Rev, Plan),
    forall(member(X, Plan), show(X)),
    length(Plan, L), N is L - 1,
    format("Solved in ~w crossings.~n", [N]).
