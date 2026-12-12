% Course: CSC266 Artificial Intelligence
% Unit 4: Knowledge Representation - Predicate Logic (facts and rules)
% A family tree written as Prolog facts, with rules that derive relations
% such as grandparent, sibling, uncle, cousin and ancestor (recursive).
% Run: swipl -q -g main -t halt ai_family_tree.pl
% Interactive: swipl ai_family_tree.pl, then ask e.g. ?- ancestor(X, sita).

% ---- Facts ------------------------------------------------------------
% parent(Parent, Child)
parent(ram, hari).
parent(sita, hari).
parent(ram, gita).
parent(sita, gita).
parent(hari, rita).
parent(hari, mohan).
parent(maya, rita).
parent(maya, mohan).
parent(gita, sunil).
parent(shyam, sunil).
parent(mohan, anil).

male(ram).   male(hari).  male(mohan). male(shyam). male(sunil). male(anil).
female(sita). female(gita). female(rita). female(maya).

% ---- Rules ------------------------------------------------------------
father(F, C) :- parent(F, C), male(F).
mother(M, C) :- parent(M, C), female(M).
child(C, P)  :- parent(P, C).
son(S, P)      :- parent(P, S), male(S).
daughter(D, P) :- parent(P, D), female(D).

grandparent(G, C) :- parent(G, P), parent(P, C).
grandfather(G, C) :- grandparent(G, C), male(G).
grandmother(G, C) :- grandparent(G, C), female(G).

% Two different people sharing a parent.  X \= Y stops "X is own sibling".
sibling(X, Y) :- parent(P, X), parent(P, Y), X \= Y.
brother(B, X) :- sibling(B, X), male(B).
sister(S, X)  :- sibling(S, X), female(S).

uncle(U, C) :- parent(P, C), brother(U, P).
aunt(A, C)  :- parent(P, C), sister(A, P).
cousin(X, Y) :- parent(PX, X), parent(PY, Y), sibling(PX, PY).

% Recursive rule: an ancestor is a parent, or a parent of an ancestor.
ancestor(A, D) :- parent(A, D).
ancestor(A, D) :- parent(A, X), ancestor(X, D).

% ---- Demo -------------------------------------------------------------
% setof/3 collects all distinct answers in sorted order.
show(Label, Template, Goal) :-
    (   setof(Template, Goal, L) -> true ; L = [] ),
    format("~w~t~30|~w~n", [Label, L]).

main :-
    writeln('Family tree queries'),
    writeln('-------------------'),
    show('Children of ram:',         C, parent(ram, C)),
    show('Father of rita:',          F, father(F, rita)),
    show('Mother of sunil:',         M, mother(M, sunil)),
    show('Grandchildren of ram:',    G, grandparent(ram, G)),
    show('Grandmother of anil:',     G, grandmother(G, anil)),
    show('Siblings of hari:',        S, sibling(S, hari)),
    show('Uncles of sunil:',         U, uncle(U, sunil)),
    show('Aunts of rita:',           A, aunt(A, rita)),
    show('Cousins of rita:',         X, cousin(X, rita)),
    show('Ancestors of anil:',       A, ancestor(A, anil)),
    show('Descendants of sita:',     D, ancestor(sita, D)),
    (   ancestor(ram, anil)
    ->  writeln('Is ram an ancestor of anil?    yes')
    ;   writeln('Is ram an ancestor of anil?    no')
    ).
