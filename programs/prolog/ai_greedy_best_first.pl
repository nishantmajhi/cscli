% Course: CSC266 Artificial Intelligence
% Unit 3.4: Informed Search - Greedy Best First Search
% Always expands the frontier node with the smallest heuristic h(n),
% ignoring the cost so far. Fast, but not guaranteed to find the cheapest
% route (compare with ai_a_star_search.pl).
% Map: Romania road map from Russell & Norvig (Fig. 3.2).
% Run: swipl -q -g main -t halt ai_greedy_best_first.pl

% ---- Romania map: road(A, B, Km) and h(City, StraightLineKmToBucharest) ----
road(arad, zerind, 75).        road(arad, sibiu, 140).
road(arad, timisoara, 118).    road(zerind, oradea, 71).
road(oradea, sibiu, 151).      road(timisoara, lugoj, 111).
road(lugoj, mehadia, 70).      road(mehadia, drobeta, 75).
road(drobeta, craiova, 120).   road(craiova, rimnicu_vilcea, 146).
road(craiova, pitesti, 138).   road(sibiu, fagaras, 99).
road(sibiu, rimnicu_vilcea, 80). road(rimnicu_vilcea, pitesti, 97).
road(fagaras, bucharest, 211). road(pitesti, bucharest, 101).
road(bucharest, giurgiu, 90).  road(bucharest, urziceni, 85).
road(urziceni, hirsova, 98).   road(hirsova, eforie, 86).
road(urziceni, vaslui, 142).   road(vaslui, iasi, 92).
road(iasi, neamt, 87).

% Roads are two-way
step(X, Y, C) :- road(X, Y, C) ; road(Y, X, C).

% h(City, StraightLineDistanceToBucharest)
h(arad, 366).      h(bucharest, 0).     h(craiova, 160).  h(drobeta, 242).
h(eforie, 161).    h(fagaras, 176).     h(giurgiu, 77).   h(hirsova, 151).
h(iasi, 226).      h(lugoj, 244).       h(mehadia, 241).  h(neamt, 234).
h(oradea, 380).    h(pitesti, 100).     h(rimnicu_vilcea, 193).
h(sibiu, 253).     h(timisoara, 329).   h(urziceni, 80).  h(vaslui, 199).
h(zerind, 374).

% Frontier entries: H-[Node|PathBackToStart]-Cost
greedy(Start, Goal) :-
    h(Start, H0),
    greedy_loop([H0-[Start]-0], Goal, []).

greedy_loop([], _, _) :- writeln('No path found.').
greedy_loop([_-[Goal|Rest]-Cost|_], Goal, _) :- !,
    reverse([Goal|Rest], Path),
    format("Path: ~w~nTotal road distance: ~w km~n", [Path, Cost]).
greedy_loop([H-[N|Rest]-Cost|Frontier], Goal, Closed) :-
    format("  expand ~w (h = ~w)~n", [N, H]),
    findall(HM-[M,N|Rest]-C1,
            ( step(N, M, C), \+ memberchk(M, [N|Rest]), \+ memberchk(M, Closed),
              h(M, HM), C1 is Cost + C ),
            Children),
    append(Frontier, Children, F1),
    keysort(F1, Sorted),               % priority queue ordered by h
    greedy_loop(Sorted, Goal, [N|Closed]).

main :-
    writeln('Greedy best-first search from arad to bucharest:'),
    greedy(arad, bucharest),
    writeln('(The optimal route is 418 km via rimnicu_vilcea and pitesti.)').
