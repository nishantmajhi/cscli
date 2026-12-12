% Course: CSC266 Artificial Intelligence
% Unit 3.3: Uninformed Search - Depth First Search and Breadth First Search
% Both searches run on the same graph (a road map) from a start node to a
% goal node. DFS keeps a path stack; BFS keeps a FIFO queue of paths.
% Run: swipl -q -g main -t halt ai_uninformed_search.pl

% edge(From, To) - undirected road map
edge(s, a). edge(s, b). edge(a, c). edge(a, d). edge(b, e).
edge(b, f). edge(d, g). edge(e, h). edge(f, g). edge(c, h).
connected(X, Y) :- edge(X, Y) ; edge(Y, X).

% Neighbours in alphabetical order makes the traces predictable.
neighbours(N, Ns) :- setof(M, connected(N, M), Ns), !.
neighbours(_, []).

% ---------- Depth First Search (recursive, avoids cycles) ----------
dfs(Start, Goal, Path) :- dfs_(Start, Goal, [Start], RevPath), reverse(RevPath, Path).
dfs_(Goal, Goal, Visited, Visited).
dfs_(Node, Goal, Visited, Path) :-
    connected(Node, Next),
    \+ memberchk(Next, Visited),
    dfs_(Next, Goal, [Next|Visited], Path).

% ---------- DFS with explicit stack and expansion order trace ----------
dfs_trace(Start, Goal) :-
    dfs_loop([[Start]], Goal, [], Order),
    format("DFS expansion order: ~w~n", [Order]).
dfs_loop([[Goal|Rest]|_], Goal, Seen, Order) :- !,
    reverse([Goal|Seen], Order),
    reverse([Goal|Rest], P), format("DFS path found:      ~w~n", [P]).
dfs_loop([[N|Rest]|Stack], Goal, Seen, Order) :-
    neighbours(N, Ns),
    findall([M,N|Rest], (member(M, Ns), \+ memberchk(M, [N|Rest]), \+ memberchk(M, Seen)), New),
    append(New, Stack, Stack1),                 % push on top (LIFO)
    dfs_loop(Stack1, Goal, [N|Seen], Order).

% ---------- Breadth First Search (queue of paths) ----------
bfs(Start, Goal) :-
    bfs_loop([[Start]], Goal, [Start], [], Order),
    format("BFS expansion order: ~w~n", [Order]).
bfs_loop([[Goal|Rest]|_], Goal, _, Exp, Order) :- !,
    reverse([Goal|Exp], Order),
    reverse([Goal|Rest], P), length(P, L), Steps is L - 1,
    format("BFS path found:      ~w (~w steps, shortest)~n", [P, Steps]).
bfs_loop([[N|Rest]|Queue], Goal, Visited, Exp, Order) :-
    neighbours(N, Ns),
    findall(M, (member(M, Ns), \+ memberchk(M, Visited)), Fresh),
    findall([M,N|Rest], member(M, Fresh), New),
    append(Queue, New, Queue1),                 % add at the back (FIFO)
    append(Visited, Fresh, Visited1),
    bfs_loop(Queue1, Goal, Visited1, [N|Exp], Order).

main :-
    writeln('Graph edges: s-a s-b a-c a-d b-e b-f d-g e-h f-g c-h'),
    writeln('Start = s, Goal = g'), nl,
    dfs_trace(s, g), nl,
    bfs(s, g), nl,
    writeln('All cycle-free paths from s to g (DFS with backtracking):'),
    forall(dfs(s, g, P), format("  ~w~n", [P])).
