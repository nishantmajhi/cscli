% Course: CSC266 Artificial Intelligence
% Lab: Recursion in PROLOG
% Recursive definitions: factorial, Fibonacci (naive and tail-recursive),
% GCD, power, sum of digits, Ackermann, and counting down.
% Run: swipl -q -g main -t halt ai_recursion.pl

% Base case first, then the recursive case.
factorial(0, 1) :- !.
factorial(N, F) :- N > 0, N1 is N - 1, factorial(N1, F1), F is N * F1.

% Naive Fibonacci: exponential, but follows the definition directly.
fib(0, 0).
fib(1, 1).
fib(N, F) :- N > 1, A is N - 1, B is N - 2, fib(A, FA), fib(B, FB), F is FA + FB.

% Tail-recursive Fibonacci with accumulators: linear time.
fib_fast(N, F) :- fib_acc(N, 0, 1, F).
fib_acc(0, A, _, A) :- !.
fib_acc(N, A, B, F) :- N1 is N - 1, C is A + B, fib_acc(N1, B, C, F).

% Euclid's algorithm
gcd(A, 0, A) :- !.
gcd(A, B, G) :- R is A mod B, gcd(B, R, G).

% power(X, N, P): P = X^N by repeated squaring
power(_, 0, 1) :- !.
power(X, N, P) :- N mod 2 =:= 0, !, H is N // 2, power(X, H, Q), P is Q * Q.
power(X, N, P) :- N1 is N - 1, power(X, N1, Q), P is X * Q.

sum_digits(N, N) :- N < 10, !.
sum_digits(N, S) :- D is N mod 10, R is N // 10, sum_digits(R, S0), S is S0 + D.

ackermann(0, N, R) :- !, R is N + 1.
ackermann(M, 0, R) :- !, M1 is M - 1, ackermann(M1, 1, R).
ackermann(M, N, R) :- M1 is M - 1, N1 is N - 1,
    ackermann(M, N1, R1), ackermann(M1, R1, R).

count_down(0) :- !, writeln('Lift off!').
count_down(N) :- write(N), write(' '), N1 is N - 1, count_down(N1).

main :-
    factorial(10, F),     format("10!            = ~w~n", [F]),
    factorial(25, F25),   format("25!            = ~w (unbounded integers)~n", [F25]),
    fib(15, Fb),          format("fib(15) naive  = ~w~n", [Fb]),
    fib_fast(90, Fb90),   format("fib(90) fast   = ~w~n", [Fb90]),
    gcd(84, 36, G),       format("gcd(84, 36)    = ~w~n", [G]),
    power(2, 64, P),      format("2^64           = ~w~n", [P]),
    sum_digits(98765, S), format("digit sum of 98765 = ~w~n", [S]),
    ackermann(2, 3, A),   format("ackermann(2,3) = ~w~n", [A]),
    write('Count down: '), count_down(5).
