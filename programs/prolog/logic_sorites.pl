% Course: CSC380 Applied Logic
% Unit 2.3: Enthymemes and Sorites - solving a sorites
% A sorites is a chain of categorical premises with one conclusion. Each
% universal premise "All X are Y" is an arrow X -> Y; "No X are Y" is
% X -> non-Y. Contraposition gives the reverse arrows. The program finds
% the chain linking the two terms that appear only once (Lewis Carroll).
% Run: swipl -q -g main -t halt logic_sorites.pl

% premise(Text, Type, Subject, Predicate)    terms may be non(T)
% Lewis Carroll, Symbolic Logic:
%   (1) No ducks waltz.
%   (2) No officers ever decline to waltz.   (= All officers are waltzers)
%   (3) All my poultry are ducks.
sorites(ducks,
  [ prem('No ducks waltz',                      e, duck, waltzer),
    prem('No officers ever decline to waltz',   a, officer, waltzer),
    prem('All my poultry are ducks',            a, poultry, duck) ]).
%   (1) Babies are illogical.
%   (2) Nobody is despised who can manage a crocodile.
%   (3) Illogical persons are despised.
sorites(babies,
  [ prem('Babies are illogical',                         a, baby, non(logical)),
    prem('Nobody is despised who can manage a crocodile', e, croc_manager, despised),
    prem('Illogical persons are despised',                a, non(logical), despised) ]).

neg(non(X), X) :- !.
neg(X, non(X)).

% Each universal premise as implications (plus its contrapositive)
arrow(Ps, X, Y) :- member(prem(_, a, X, Y), Ps).
arrow(Ps, X, Y) :- member(prem(_, e, X, P), Ps), neg(P, Y).
arrow(Ps, X, Y) :- member(prem(_, a, A, B), Ps), neg(B, X), neg(A, Y).
arrow(Ps, X, Y) :- member(prem(_, e, A, B), Ps), X = B, neg(A, Y).

% path(Ps, From, To, Path): depth-first, no repeated terms
path(_, T, T, _, [T]).
path(Ps, From, To, Seen, [From|Rest]) :-
    arrow(Ps, From, Next), \+ memberchk(Next, Seen),
    path(Ps, Next, To, [Next|Seen], Rest).

% Terms occurring in only one premise are the subject/predicate of the conclusion
base(non(X), X) :- !.
base(X, X).
end_terms(Ps, Ends) :-
    findall(B, ( member(prem(_, _, S, P), Ps), member(T, [S, P]), base(T, B) ), Bs),
    msort(Bs, Sorted), clumped_pairs(Sorted, Counts),
    findall(B, member(B-1, Counts), Ends).
clumped_pairs(L, Ps) :- clumped(L, Ps).

conclusion(Ps, S, Concl, Path) :-
    end_terms(Ps, [A, B]),
    member(S-O, [A-B, B-A]),
    member(Pred, [O, non(O)]),
    path(Ps, S, Pred, [S], Path), !,
    ( Pred = non(X) -> format(atom(Concl), "No ~w is ~w", [S, X])
    ; format(atom(Concl), "All ~w are ~w", [S, Pred]) ).

solve(Name) :-
    sorites(Name, Ps),
    format("~nSorites '~w':~n", [Name]),
    forall(nth1(I, Ps, prem(T, _, _, _)), format("  (~w) ~w~n", [I, T])),
    (   conclusion(Ps, _, C, Path)
    ->  maplist(term_name, Path, Names), atomic_list_concat(Names, ' -> ', PA),
        format("  chain of terms: ~w~n  conclusion: ~w~n", [PA, C])
    ;   writeln('  no conclusion found')
    ).

term_name(non(X), N) :- !, atom_concat('non-', X, N).
term_name(X, X).

main :- solve(ducks), solve(babies).
