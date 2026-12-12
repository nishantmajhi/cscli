% Course: CSC266 Artificial Intelligence
% Unit 3.5: Game playing - Tic-Tac-Toe with Minimax search
% Board = list of 9 cells (x, o or e for empty). X maximises (+1 win),
% O minimises (-1 win), 0 is a draw. The demo lets minimax play both sides
% from a given position; play/0 lets you play O against the computer.
% Run (demo):        swipl -q -g main -t halt ai_tic_tac_toe_minimax.pl
% Run (interactive): swipl -q -g play -t halt ai_tic_tac_toe_minimax.pl
%                    (enter a cell number 1-9 followed by a full stop)

line(1,2,3). line(4,5,6). line(7,8,9). line(1,4,7).
line(2,5,8). line(3,6,9). line(1,5,9). line(3,5,7).

win(B, P) :- line(I, J, K), nth1(I, B, P), nth1(J, B, P), nth1(K, B, P).
full(B) :- \+ memberchk(e, B).

other(x, o). other(o, x).

% Put player P in cell I (1-based) of board B
move(B, P, I, B1) :- nth1(I, B, e), set_cell(B, I, P, B1).
set_cell([_|T], 1, P, [P|T]) :- !.
set_cell([H|T], I, P, [H|R]) :- I1 is I - 1, set_cell(T, I1, P, R).

% minimax(Board, PlayerToMove, Value)
minimax(B, _, 1)  :- win(B, x), !.
minimax(B, _, -1) :- win(B, o), !.
minimax(B, _, 0)  :- full(B), !.
minimax(B, P, V) :-
    other(P, Q),
    findall(V1, ( move(B, P, _, B1), minimax(B1, Q, V1) ), Vs),
    ( P == x -> max_list(Vs, V) ; min_list(Vs, V) ).

% best_move(Board, Player, Cell, Value): pick the move with the best value
best_move(B, P, Cell, Val) :-
    other(P, Q),
    findall(V-I, ( move(B, P, I, B1), minimax(B1, Q, V) ), Pairs),
    ( P == x -> max_member(Val-Cell, Pairs)
    ; msort(Pairs, [Val-Cell|_]) ).

show(B) :-
    forall(member(R, [0, 3, 6]),
           ( forall(between(1, 3, C), ( I is R + C, nth1(I, B, X),
                                        ( X == e -> write(' .') ; format(" ~w", [X]) ) )),
             nl )).

game_over(B) :- win(B, x), !, writeln('X wins.').
game_over(B) :- win(B, o), !, writeln('O wins.').
game_over(B) :- full(B), writeln('Draw.').

auto_play(B, _) :- game_over(B), !.
auto_play(B, P) :-
    best_move(B, P, I, V),
    format("~w plays cell ~w (minimax value ~w)~n", [P, I, V]),
    move(B, P, I, B1), show(B1),
    other(P, Q), auto_play(B1, Q).

main :-
    B0 = [x,e,e,
          e,o,e,
          e,e,e],
    writeln('Start position (X to move):'), show(B0),
    auto_play(B0, x), nl,
    B1 = [x,x,e,
          o,o,e,
          e,e,e],
    writeln('Position where X can win at once (X to move):'), show(B1),
    best_move(B1, x, I, V),
    format("Minimax chooses cell ~w with value ~w.~n", [I, V]).

% ---- Interactive game: you are O, computer is X and moves first ----
play :- writeln('Cells are numbered 1-9, row by row.'), human_loop([e,e,e,e,e,e,e,e,e], x).
human_loop(B, _) :- game_over(B), !.
human_loop(B, x) :-
    best_move(B, x, I, _), move(B, x, I, B1),
    format("Computer plays ~w~n", [I]), show(B1), human_loop(B1, o).
human_loop(B, o) :-
    write('Your move (1-9): '), read(I),
    (   integer(I), move(B, o, I, B1) -> show(B1), human_loop(B1, x)
    ;   writeln('Illegal move, try again.'), human_loop(B, o)
    ).
