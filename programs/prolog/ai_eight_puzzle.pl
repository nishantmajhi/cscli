% Course: CSC266 Artificial Intelligence
% Unit 3.4: Informed Search - 8-puzzle solved with A*
% State = list of 9 tiles read row by row, 0 = blank. The heuristic is the
% sum of Manhattan distances of tiles from their goal squares (admissible),
% so A* finds a shortest solution. Also counts misplaced tiles for comparison.
% Run: swipl -q -g main -t halt ai_eight_puzzle.pl

goal_state([1,2,3,
            4,5,6,
            7,8,0]).

% Blank moves: index arithmetic on a 3x3 board (0-based index I)
blank_move(I, J, up)    :- I >= 3, J is I - 3.
blank_move(I, J, down)  :- I < 6,  J is I + 3.
blank_move(I, J, left)  :- I mod 3 > 0, J is I - 1.
blank_move(I, J, right) :- I mod 3 < 2, J is I + 1.

swap(S, I, J, S1) :-
    nth0(I, S, A), nth0(J, S, B),
    set_nth(S, I, B, T), set_nth(T, J, A, S1).
set_nth([_|T], 0, X, [X|T]) :- !.
set_nth([H|T], N, X, [H|R]) :- N1 is N - 1, set_nth(T, N1, X, R).

successor(S, Move, S1) :-
    nth0(I, S, 0), blank_move(I, J, Move), swap(S, I, J, S1).

% Manhattan distance heuristic
manhattan(S, H) :-
    goal_state(G),
    findall(D, ( nth0(I, S, T), T =\= 0, nth0(K, G, T),
                 D is abs(I // 3 - K // 3) + abs(I mod 3 - K mod 3) ), Ds),
    sum_list(Ds, H).

misplaced(S, H) :-
    goal_state(G),
    findall(x, ( nth0(I, S, T), T =\= 0, nth0(I, G, T2), T =\= T2 ), L),
    length(L, H).

% A*: frontier of F-G-State-Moves, closed set as an assoc for speed
astar(Start, Moves, Expanded) :-
    manhattan(Start, H),
    empty_assoc(C0),
    astar_([H-0-Start-[]], C0, 0, RevMoves, Expanded),
    reverse(RevMoves, Moves).

astar_([_-_-S-Ms|_], _, N, Ms, N) :- goal_state(S), !.
astar_([_-_-S-_|Rest], Closed, N, Ms, E) :-
    get_assoc(S, Closed, _), !,
    astar_(Rest, Closed, N, Ms, E).
astar_([_-G-S-Ms|Rest], Closed, N, Sol, E) :-
    put_assoc(S, Closed, true, Closed1),
    G1 is G + 1,
    findall(F-G1-S1-[M|Ms],
            ( successor(S, M, S1), \+ get_assoc(S1, Closed1, _),
              manhattan(S1, H), F is G1 + H ), Kids),
    append(Rest, Kids, Front0),
    keysort(Front0, Front),
    N1 is N + 1,
    astar_(Front, Closed1, N1, Sol, E).

print_board(S) :-
    forall(between(0, 2, R),
           ( forall(between(0, 2, C),
                    ( I is R * 3 + C, nth0(I, S, T),
                      ( T =:= 0 -> write('  _') ; format("  ~w", [T]) ) )),
             nl )).

replay(_, []).
replay(S, [M|Ms]) :-
    successor(S, M, S1), !,
    format("move blank ~w:~n", [M]), print_board(S1),
    replay(S1, Ms).

main :-
    Start = [1,2,3,
             0,4,6,
             7,5,8],
    writeln('Start state:'), print_board(Start),
    manhattan(Start, H1), misplaced(Start, H2),
    format("Manhattan distance h = ~w, misplaced tiles h = ~w~n", [H1, H2]),
    astar(Start, Moves, Exp),
    length(Moves, L),
    format("A* solution (~w moves, ~w nodes expanded): ~w~n", [L, Exp, Moves]),
    replay(Start, Moves), nl,
    Hard = [5,2,8, 4,1,7, 0,3,6],
    format("Harder start ~w~n", [Hard]),
    astar(Hard, M2, E2), length(M2, L2),
    format("A* finds an optimal solution of ~w moves (~w nodes expanded).~n", [L2, E2]).
