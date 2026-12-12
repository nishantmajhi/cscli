% Course: CSC266 Artificial Intelligence
% Unit 3.6: Constraint Satisfaction Problems - Cryptarithmetic
% Solves SEND + MORE = MONEY and TWO + TWO = FOUR. Each letter is a
% distinct digit; leading letters are non-zero. Digits are chosen by
% select/3 (all different) and the column sums are checked with carries
% as soon as possible so that the search is pruned early.
% Run: swipl -q -g main -t halt ai_cryptarithmetic.pl

digit_pick(X, Ds, Rest) :- select(X, Ds, Rest).

% SEND + MORE = MONEY, column by column from the right with carries C1..C4
send_more_money([S,E,N,D,M,O,R,Y]) :-
    Digits = [0,1,2,3,4,5,6,7,8,9],
    M = 1,                                   % MONEY has 5 digits, so M = 1
    select(M, Digits, D0),
    digit_pick(D, D0, D1), digit_pick(E, D1, D2),
    Y is (D + E) mod 10, C1 is (D + E) // 10, select(Y, D2, D3),
    digit_pick(N, D3, D4), digit_pick(R, D4, D5),
    E =:= (N + R + C1) mod 10, C2 is (N + R + C1) // 10,
    digit_pick(O, D5, D6),
    N =:= (E + O + C2) mod 10, C3 is (E + O + C2) // 10,
    digit_pick(S, D6, _), S > 0,
    O =:= (S + M + C3) mod 10, M =:= (S + M + C3) // 10.

% TWO + TWO = FOUR (generate and test, simpler to read)
two_two_four([T,W,O,F,U,R]) :-
    Ds = [0,1,2,3,4,5,6,7,8,9],
    select(T, Ds, D1), T > 0, select(W, D1, D2), select(O, D2, D3),
    select(F, D3, D4), F > 0, select(U, D4, D5), select(R, D5, _),
    TWO is 100*T + 10*W + O,
    FOUR is 1000*F + 100*O + 10*U + R,
    FOUR =:= TWO + TWO.

main :-
    send_more_money([S,E,N,D,M,O,R,Y]),
    format("SEND + MORE = MONEY~n  S=~w E=~w N=~w D=~w M=~w O=~w R=~w Y=~w~n",
           [S,E,N,D,M,O,R,Y]),
    format("  ~w~w~w~w + ~w~w~w~w = ~w~w~w~w~w~n", [S,E,N,D, M,O,R,E, M,O,N,E,Y]),
    findall(L, two_two_four(L), Sols),
    length(Sols, K),
    format("TWO + TWO = FOUR has ~w solutions, e.g.:~n", [K]),
    Sols = [[T,W,O2,F,U,R2]|_],
    format("  ~w~w~w + ~w~w~w = ~w~w~w~w~n", [T,W,O2, T,W,O2, F,O2,U,R2]).
