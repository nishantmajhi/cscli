% Course: CSC266 Artificial Intelligence
% Lab: Controlling backtracking in PROLOG - cut (!), fail, negation as failure
% Shows green vs red cuts, the cut-fail combination, \+ (negation as
% failure), and fail-driven loops that print all solutions.
% Run: swipl -q -g main -t halt ai_cut_and_fail.pl

% --- 1. Without cut: max/3 gives a wrong second answer on backtracking ----
max_nocut(X, Y, X) :- X >= Y.
max_nocut(_, Y, Y).          % missing the test X < Y

% --- 2. Red cut: committing to the first clause fixes it -----------------
max_cut(X, Y, X) :- X >= Y, !.
max_cut(_, Y, Y).

% --- 3. Green cut: does not change the answers, only avoids useless work ---
grade(M, distinction) :- M >= 80, !.
grade(M, first)       :- M >= 60, M < 80, !.
grade(M, second)      :- M >= 45, M < 60, !.
grade(M, fail)        :- M < 45.

% --- 4. Cut-fail: "Mary likes all animals except snakes" ----------------
animal(dog). animal(cat). animal(snake).
snake(snake).
likes(mary, X) :- snake(X), !, fail.
likes(mary, X) :- animal(X).

% --- 5. Negation as failure with \+ ---------------------------------------
bird(tweety). bird(pingu). bird(polly).
penguin(pingu).
can_fly(X) :- bird(X), \+ penguin(X).

% my_not/1 is how \+ can be defined using cut and fail
my_not(G) :- call(G), !, fail.
my_not(_).

% --- 6. Fail-driven loop ---------------------------------------------------
print_all_birds :- bird(X), format("  bird: ~w~n", [X]), fail.
print_all_birds.

main :-
    writeln('1. max without cut, all answers for max(5,3,M):'),
    forall(max_nocut(5, 3, M), format("     M = ~w~n", [M])),
    writeln('2. max with cut, all answers for max(5,3,M):'),
    forall(max_cut(5, 3, M2), format("     M = ~w~n", [M2])),
    writeln('3. Grades using green cuts:'),
    forall(member(Mk, [92, 67, 50, 30]),
           ( grade(Mk, G), format("     ~w -> ~w~n", [Mk, G]) )),
    writeln('4. Cut-fail, which animals does mary like?'),
    forall(animal(A), ( likes(mary, A) -> format("     ~w: yes~n", [A])
                                       ;  format("     ~w: no~n", [A]) )),
    writeln('5. Negation as failure, who can fly?'),
    forall(bird(B), ( can_fly(B) -> format("     ~w: yes~n", [B])
                                 ;  format("     ~w: no~n", [B]) )),
    ( my_not(penguin(tweety)) -> writeln('   my_not(penguin(tweety)) succeeds') ; true ),
    writeln('6. Fail-driven loop:'),
    print_all_birds.
