% Course: CSC266 Artificial Intelligence
% Lab: Recursion / problem decomposition - Tower of Hanoi
% To move N discs from A to C: move N-1 to B, move the largest to C, then
% move N-1 from B to C. Needs 2^N - 1 moves.
% Run: swipl -q -g main -t halt ai_tower_of_hanoi.pl

hanoi(0, _, _, _) :- !.
hanoi(N, From, To, Via) :-
    N1 is N - 1,
    hanoi(N1, From, Via, To),
    format("  move disc ~w from ~w to ~w~n", [N, From, To]),
    hanoi(N1, Via, To, From).

% Count moves without printing
moves(0, 0) :- !.
moves(N, M) :- N1 is N - 1, moves(N1, M1), M is 2 * M1 + 1.

main :-
    writeln('Tower of Hanoi with 3 discs (pegs left, middle, right):'),
    hanoi(3, left, right, middle),
    moves(3, M3), format("Total moves: ~w~n~n", [M3]),
    forall(member(N, [4, 10, 20, 64]),
           ( moves(N, M), format("Moves needed for ~w discs: ~w~n", [N, M]) )).
