% Course: CSC380 Applied Logic
% Unit 2.2: Standard-form Categorical Syllogism - Mood and Figure,
% Syllogistic Rules and Fallacies.
% A syllogism is given by its mood (e.g. aaa) and figure (1-4). The six
% rules (Copi) are checked and the fallacy committed is named. Finally all
% 256 forms are tested and the 15 unconditionally valid ones listed.
% Run: swipl -q -g main -t halt logic_syllogism_rules.pl

% Figure gives the position of the middle term M:
%   1: M-P / S-M    2: P-M / S-M    3: M-P / M-S    4: P-M / M-S
figure(1, (m-p), (s-m)).
figure(2, (p-m), (s-m)).
figure(3, (m-p), (m-s)).
figure(4, (p-m), (m-s)).

% prop(Type, Subject, Predicate)
syllogism([MajT, MinT, ConT], Fig, [prop(MajT, A, B), prop(MinT, C, D), prop(ConT, s, p)]) :-
    figure(Fig, (A-B), (C-D)).

distributes(prop(T, S, _), S) :- memberchk(T, [a, e]).
distributes(prop(T, _, P), P) :- memberchk(T, [e, o]).
negative(prop(T, _, _)) :- memberchk(T, [e, o]).
universal(prop(T, _, _)) :- memberchk(T, [a, e]).

% fallacy(Premises+Conclusion, Name): succeeds for every broken rule
fallacy([P1, P2, _], 'undistributed middle (rule 2)') :-
    \+ distributes(P1, m), \+ distributes(P2, m).
fallacy([P1, _, C], 'illicit major (rule 3)') :-
    distributes(C, p), \+ distributes(P1, p).
fallacy([_, P2, C], 'illicit minor (rule 3)') :-
    distributes(C, s), \+ distributes(P2, s).
fallacy([P1, P2, _], 'exclusive premises (rule 4)') :-
    negative(P1), negative(P2).
fallacy([P1, P2, C], 'affirmative conclusion from a negative premise (rule 5)') :-
    ( negative(P1) ; negative(P2) ), \+ negative(C).
fallacy([P1, P2, C], 'negative conclusion from affirmative premises (rule 5)') :-
    \+ negative(P1), \+ negative(P2), negative(C).
fallacy([P1, P2, C], 'existential fallacy (rule 6)') :-
    universal(P1), universal(P2), \+ universal(C).

valid(Mood, Fig) :- syllogism(Mood, Fig, Props), \+ fallacy(Props, _).

text(prop(T, X, Y), Txt) :-
    nm(X, NX), nm(Y, NY),
    ( T == a -> F = "All ~w are ~w" ; T == e -> F = "No ~w are ~w"
    ; T == i -> F = "Some ~w are ~w" ; F = "Some ~w are not ~w" ),
    format(atom(Txt), F, [NX, NY]).
nm(s, 'S'). nm(p, 'P'). nm(m, 'M').

check(Mood, Fig) :-
    syllogism(Mood, Fig, Props), atomic_list_concat(Mood, M), upcase_atom(M, UM),
    maplist(text, Props, [T1, T2, T3]),
    format("~n~w-~w:  ~w; ~w; so ~w~n", [UM, Fig, T1, T2, T3]),
    findall(F, fallacy(Props, F), Fs),
    ( Fs == [] -> writeln('   VALID (no rule broken)')
    ; forall(member(F, Fs), format("   breaks: ~w~n", [F])) ).

main :-
    check([a, a, a], 1),          % Barbara
    check([e, i, o], 2),          % Festino
    check([a, a, a], 2),          % undistributed middle
    check([a, e, e], 1),          % illicit major
    check([e, o, o], 3),          % exclusive premises
    check([a, a, i], 3),          % Darapti: existential fallacy (Boolean)
    nl, writeln('All unconditionally valid forms among the 256 (Boolean standpoint):'),
    findall(Name, ( member(F, [1, 2, 3, 4]),
                    M = [_, _, _], maplist([X]>>member(X, [a, e, i, o]), M),
                    valid(M, F),
                    atomic_list_concat(M, A), upcase_atom(A, U), format(atom(Name), "~w-~w", [U, F]) ),
            Valid),
    length(Valid, N),
    format("  ~w~n  (~w forms)~n", [Valid, N]).
