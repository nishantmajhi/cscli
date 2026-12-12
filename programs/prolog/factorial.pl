% Course: CSC266 Artificial Intelligence
% Lab: introduction to Prolog - recursive rules and arithmetic with is/2
% factorial(N, F): 0! = 1, and N! = N x (N-1)! for N > 0. The cut in the
% first clause stops Prolog from trying the second clause for N = 0.
% Prolog integers are unbounded, so any N works.
% Run: swipl -q -g main -t halt factorial.pl   (type the number followed by a full stop, e.g. 5.)

factorial(0, 1) :- !.
factorial(N, F) :-
    N > 0,
    N1 is N - 1,
    factorial(N1, F1),
    F is N * F1.

main :-
    write('Enter a number: '),
    read(N),
    (   N < 0
    ->  write('Factorial of negative number can\'t be calculated!'), nl
    ;   factorial(N, F),
        format('Factorial of ~w = ~w~n', [N, F])
    ).
