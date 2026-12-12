% Course: CSC266 Artificial Intelligence
% Unit 3.1: State space search / planning - Monkey and Banana problem
% A monkey at the door, a box at the window, bananas hanging in the middle.
% State = state(MonkeyPos, OnBox, BoxPos, HasBanana). Moves: walk, push,
% climb, grasp. Iterative deepening finds the shortest plan.
% Run: swipl -q -g main -t halt ai_monkey_banana.pl

place(door). place(middle). place(window).

% move(State, Action, NewState)
move(state(middle, onbox, middle, hasnot), grasp,
     state(middle, onbox, middle, has)).
move(state(P, onfloor, P, H), climb,
     state(P, onbox, P, H)).
move(state(P1, onfloor, P1, H), push(P1, P2),
     state(P2, onfloor, P2, H)) :- place(P2), P1 \== P2.
move(state(P1, onfloor, B, H), walk(P1, P2),
     state(P2, onfloor, B, H)) :- place(P2), P1 \== P2.

% plan(State, Plan, Depth): depth-limited search
plan(state(_, _, _, has), [], _).
plan(S, [A|As], D) :- D > 0, D1 is D - 1, move(S, A, S1), plan(S1, As, D1).

main :-
    Start = state(door, onfloor, window, hasnot),
    format("Start: ~w~n", [Start]),
    between(1, 10, D), plan(Start, Plan, D), !,
    format("Shortest plan (~w actions):~n", [D]),
    forall(nth1(I, Plan, A), format("  ~w. ~w~n", [I, A])),
    writeln('The monkey gets the banana.').
