% Course: CSC266 Artificial Intelligence
% Unit 3.1: Problem as a state space search - Water Jug Problem
% A 4-litre jug and a 3-litre jug, no markings. Get exactly 2 litres in the
% 4-litre jug. State = jugs(A, B). BFS gives the shortest sequence of moves.
% Run: swipl -q -g main -t halt ai_water_jug.pl

cap_a(4).
cap_b(3).

% move(State, Action, NewState) - the production rules
move(jugs(A, B), 'fill the 4L jug',    jugs(CA, B)) :- cap_a(CA), A < CA.
move(jugs(A, B), 'fill the 3L jug',    jugs(A, CB)) :- cap_b(CB), B < CB.
move(jugs(A, B), 'empty the 4L jug',   jugs(0, B))  :- A > 0.
move(jugs(A, B), 'empty the 3L jug',   jugs(A, 0))  :- B > 0.
move(jugs(A, B), 'pour 4L into 3L',    jugs(A1, B1)) :-
    cap_b(CB), A > 0, B < CB,
    T is min(A, CB - B), A1 is A - T, B1 is B + T.
move(jugs(A, B), 'pour 3L into 4L',    jugs(A1, B1)) :-
    cap_a(CA), B > 0, A < CA,
    T is min(B, CA - A), A1 is A + T, B1 is B - T.

goal(jugs(2, _)).

% BFS over paths of the form [State-Action, ...] (most recent first)
solve(Start, Plan) :- bfs([[Start-start]], [Start], Rev), reverse(Rev, Plan).

bfs([[S-A|Path]|_], _, [S-A|Path]) :- goal(S), !.
bfs([[S-A|Path]|Queue], Seen, Sol) :-
    findall([N-Act, S-A|Path], ( move(S, Act, N), \+ memberchk(N, Seen) ), Children),
    findall(N, member([N-_|_], Children), Ns),
    append(Seen, Ns, Seen1),
    append(Queue, Children, Queue1),
    bfs(Queue1, Seen1, Sol).

main :-
    writeln('Water jug problem: 4L and 3L jugs, goal = 2L in the 4L jug'),
    solve(jugs(0, 0), Plan),
    length(Plan, L), Moves is L - 1,
    forall(member(jugs(A, B)-Act, Plan),
           format("  ~w~t~22|-> (4L: ~w, 3L: ~w)~n", [Act, A, B])),
    format("Solved in ~w moves.~n", [Moves]).
