% Course: CSC266 Artificial Intelligence
% Lab: List processing in PROLOG
% Classic list predicates written from scratch with recursion: length,
% membership, append, reverse, last, nth, delete, max, sum, sort, flatten.
% Run: swipl -q -g main -t halt ai_list_processing.pl

% my_length(List, N)
my_length([], 0).
my_length([_|T], N) :- my_length(T, N0), N is N0 + 1.

% my_member(X, List)
my_member(X, [X|_]).
my_member(X, [_|T]) :- my_member(X, T).

% my_append(L1, L2, L3): L3 is L1 followed by L2
my_append([], L, L).
my_append([H|T], L, [H|R]) :- my_append(T, L, R).

% Reverse with an accumulator (linear time)
my_reverse(L, R) :- rev_acc(L, [], R).
rev_acc([], Acc, Acc).
rev_acc([H|T], Acc, R) :- rev_acc(T, [H|Acc], R).

my_last([X], X).
my_last([_|T], X) :- my_last(T, X).

% my_nth(N, List, X): X is the N-th element (1-based)
my_nth(1, [X|_], X) :- !.
my_nth(N, [_|T], X) :- N > 1, N1 is N - 1, my_nth(N1, T, X).

% delete_all(X, List, Result): remove every occurrence of X
delete_all(_, [], []).
delete_all(X, [X|T], R) :- !, delete_all(X, T, R).
delete_all(X, [H|T], [H|R]) :- delete_all(X, T, R).

my_sum([], 0).
my_sum([H|T], S) :- my_sum(T, S0), S is S0 + H.

my_max([X], X).
my_max([H|T], M) :- my_max(T, M0), ( H > M0 -> M = H ; M = M0 ).

% Insertion sort
insert_sorted(X, [], [X]).
insert_sorted(X, [H|T], [X,H|T]) :- X =< H, !.
insert_sorted(X, [H|T], [H|R]) :- insert_sorted(X, T, R).
insertion_sort([], []).
insertion_sort([H|T], S) :- insertion_sort(T, S0), insert_sorted(H, S0, S).

% Quicksort with partition
quick_sort([], []).
quick_sort([P|T], S) :-
    partition_list(P, T, Small, Big),
    quick_sort(Small, S1), quick_sort(Big, S2),
    my_append(S1, [P|S2], S).
partition_list(_, [], [], []).
partition_list(P, [H|T], [H|S], B) :- H =< P, !, partition_list(P, T, S, B).
partition_list(P, [H|T], S, [H|B]) :- partition_list(P, T, S, B).

% my_flatten(Nested, Flat)
my_flatten([], []) :- !.
my_flatten([H|T], F) :- !, my_flatten(H, FH), my_flatten(T, FT), my_append(FH, FT, F).
my_flatten(X, [X]).

% palindrome(List)
palindrome(L) :- my_reverse(L, L).

main :-
    L = [5, 3, 8, 1, 9, 2],
    format("List:            ~w~n", [L]),
    my_length(L, N),        format("Length:          ~w~n", [N]),
    ( my_member(8, L) -> M = yes ; M = no ),
                            format("Is 8 a member?   ~w~n", [M]),
    my_append(L, [10, 11], A), format("Append [10,11]:  ~w~n", [A]),
    my_reverse(L, R),       format("Reverse:         ~w~n", [R]),
    my_last(L, La),         format("Last element:    ~w~n", [La]),
    my_nth(3, L, X3),       format("3rd element:     ~w~n", [X3]),
    delete_all(3, [3,1,3,2], D), format("Delete 3 from [3,1,3,2]: ~w~n", [D]),
    my_sum(L, S),           format("Sum:             ~w~n", [S]),
    my_max(L, Mx),          format("Maximum:         ~w~n", [Mx]),
    insertion_sort(L, IS),  format("Insertion sort:  ~w~n", [IS]),
    quick_sort(L, QS),      format("Quick sort:      ~w~n", [QS]),
    my_flatten([1,[2,[3,4]],[],5], F), format("Flatten [1,[2,[3,4]],[],5]: ~w~n", [F]),
    ( palindrome([r,a,d,a,r]) -> P = yes ; P = no ),
    format("Is [r,a,d,a,r] a palindrome? ~w~n", [P]),
    % append/3 run "backwards" splits a list in every possible way
    writeln('All ways to split [a,b,c] with append:'),
    forall(my_append(X, Y, [a,b,c]), format("  ~w + ~w~n", [X, Y])).
