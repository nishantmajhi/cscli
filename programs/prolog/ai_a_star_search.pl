% Course: CSC266 Artificial Intelligence
% Unit 3.4: Informed Search - A* Search
% Expands the node with the smallest f(n) = g(n) + h(n), where g is the
% cost so far and h the straight-line distance. With an admissible h, A*
% returns the optimal path.
% Map: Romania road map from Russell & Norvig (Fig. 3.2).
% Run: swipl -q -g main -t halt ai_a_star_search.pl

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

% Frontier entries: F-node(City, G, PathBackToStart)
astar(Start, Goal) :-
    h(Start, H),
    astar_loop([H-node(Start, 0, [Start])], Goal, []).

astar_loop([], _, _) :- writeln('No path found.').
astar_loop([_-node(Goal, G, Rev)|_], Goal, _) :- !,
    reverse(Rev, Path),
    format("Optimal path: ~w~nCost: ~w km~n", [Path, G]).
astar_loop([_-node(N, _, _)|Frontier], Goal, Closed) :-
    memberchk(N, Closed), !,                     % already expanded more cheaply
    astar_loop(Frontier, Goal, Closed).
astar_loop([F-node(N, G, Rev)|Frontier], Goal, Closed) :-
    h(N, H),
    format("  expand ~w~t~26|g = ~w~t~36|h = ~w~t~46|f = ~w~n", [N, G, H, F]),
    findall(F1-node(M, G1, [M|Rev]),
            ( step(N, M, C), \+ memberchk(M, Closed),
              G1 is G + C, h(M, HM), F1 is G1 + HM ),
            Children),
    append(Frontier, Children, Fr1),
    keysort(Fr1, Sorted),
    astar_loop(Sorted, Goal, [N|Closed]).

main :-
    writeln('A* search from arad to bucharest:'),
    astar(arad, bucharest), nl,
    writeln('A* search from timisoara to bucharest:'),
    astar(timisoara, bucharest).
