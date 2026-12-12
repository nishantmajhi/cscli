% Course: CSC266 Artificial Intelligence
% Unit 3.3: Uninformed Search - Bidirectional Search
% Two breadth-first searches run at the same time, one forward from the
% start and one backward from the goal; they stop when the frontiers meet.
% Run: swipl -q -g main -t halt ai_bidirectional_search.pl

edge(1, 2). edge(1, 3). edge(2, 4). edge(3, 5). edge(4, 6). edge(5, 6).
edge(6, 7). edge(7, 8). edge(7, 9). edge(8, 10). edge(9, 11). edge(10, 12).
edge(11, 12). edge(12, 13). edge(4, 14). edge(14, 15).
adj(X, Y) :- edge(X, Y) ; edge(Y, X).

% Each side keeps Parents: list of Node-Parent pairs, and a frontier list.
bidir(S, G, Path) :-
    search([S], [S-none], [G], [G-none], 1, Path).

search(FF, FP, BF, BP, Step, Path) :-
    format("  step ~w: forward frontier ~w, backward frontier ~w~n", [Step, FF, BF]),
    (   member(M, FF), memberchk(M-_, BP)          % frontiers meet
    ->  format("  frontiers meet at ~w~n", [M]),
        trace_back(M, FP, Front), reverse(Front, F1),
        trace_back(M, BP, [_|Back]),
        append(F1, Back, Path)
    ;   FF == [] ; BF == []
    ->  fail
    ;   expand(FF, FP, FF1, FP1),                  % one level forward
        (   member(M, FF1), memberchk(M-_, BP)
        ->  search(FF1, FP1, BF, BP, Step, Path)
        ;   expand(BF, BP, BF1, BP1),              % one level backward
            Step1 is Step + 1,
            search(FF1, FP1, BF1, BP1, Step1, Path)
        )
    ).

expand(Frontier, Parents, NewFrontier, NewParents) :-
    findall(M-N, ( member(N, Frontier), adj(N, M), \+ memberchk(M-_, Parents) ), Pairs0),
    remove_dup_keys(Pairs0, Pairs),
    findall(M, member(M-_, Pairs), NewFrontier),
    append(Parents, Pairs, NewParents).

remove_dup_keys([], []).
remove_dup_keys([K-V|T], [K-V|R]) :- exclude([K2-_]>>(K2 == K), T, T1), remove_dup_keys(T1, R).

trace_back(none, _, []) :- !.
trace_back(N, Parents, [N|Rest]) :- memberchk(N-P, Parents), trace_back(P, Parents, Rest).

main :-
    writeln('Bidirectional BFS from 1 to 13:'),
    bidir(1, 13, P),
    format("Path: ~w~n", [P]).
