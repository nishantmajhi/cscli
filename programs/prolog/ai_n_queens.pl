% Course: CSC266 Artificial Intelligence
% Unit 3.6: Constraint Satisfaction - N-Queens by backtracking
% Place N queens so none attack each other. Queens(i) = column of the queen
% in row i. Each new queen is checked against the earlier ones; failure
% causes Prolog to backtrack automatically.
% Run: swipl -q -g main -t halt ai_n_queens.pl

queens(N, Qs) :-
    numlist(1, N, Cols),
    place(Cols, [], Qs).

% place(Remaining columns, Placed so far, Solution)
place([], Qs, Qs).
place(Cols, Placed, Qs) :-
    select(C, Cols, Rest),          % choose a column for the next row
    safe(C, Placed, 1),             % prune immediately (forward checking)
    place(Rest, [C|Placed], Qs).

% No queen on the same diagonal: |col difference| =\= row distance
safe(_, [], _).
safe(C, [Q|Qs], D) :-
    abs(C - Q) =\= D,
    D1 is D + 1,
    safe(C, Qs, D1).

print_board(Qs) :-
    length(Qs, N),
    forall(member(Q, Qs),
           ( forall(between(1, N, C), ( C =:= Q -> write(' Q') ; write(' .') )), nl )).

main :-
    queens(8, Qs),
    format("First solution for 8 queens (column per row): ~w~n", [Qs]),
    print_board(Qs),
    forall(member(N, [4, 5, 6, 7, 8]),
           ( aggregate_all(count, queens(N, _), K),
             format("Number of solutions for N = ~w: ~w~n", [N, K]) )).
