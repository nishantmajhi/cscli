% Course: CSC380 Applied Logic
% Unit 1: Argument Analysis - recognizing arguments, premise and conclusion
% indicators, and diagramming arguments.
% Splits a passage into statements, finds premise indicators ("since",
% "because") and conclusion indicators ("therefore", "so"), labels each
% statement, and prints a simple argument diagram (support links).
% Run: swipl -q -g main -t halt logic_recognizing_arguments.pl

conclusion_indicator([therefore]). conclusion_indicator([hence]).
conclusion_indicator([thus]).      conclusion_indicator([so]).
conclusion_indicator([consequently]). conclusion_indicator([it, follows, that]).
conclusion_indicator([we, can, conclude, that]). conclusion_indicator([accordingly]).
premise_indicator([since]).   premise_indicator([because]).
premise_indicator([for]).     premise_indicator([given, that]).
premise_indicator([as, shown, by]). premise_indicator([inasmuch, as]).

% Split text into sentences (on . ; !) and then into lowercase words
sentences(Text, Ss) :-
    split_string(Text, ".;!", " ", Parts0),
    exclude(==(""), Parts0, Parts),
    maplist([P, W]>>( string_lower(P, L), split_string(L, " ,", " ,", W0),
                      exclude(==(""), W0, W1), maplist(atom_string, W, W1) ), Parts, Ss).

% classify(Words, Role, Statement): strips the indicator words off
% "Since A and since B, we can conclude that C" inside one sentence
classify(Ws, mixed2(Ps, C), []) :- conclusion_indicator(I), append(A0, Rest, Ws), A0 \== [],
    append(I, C, Rest), C \== [], !,
    split_premises(A0, Ps).
classify(Ws, conclusion, Rest) :- conclusion_indicator(I), append(I, Rest, Ws), !.
classify(Ws, premise, Rest)    :- premise_indicator(I), append(I, Rest, Ws), !.
% "A, because B" inside one sentence: B premise, A conclusion
classify(Ws, mixed(A, B), []) :- premise_indicator(I), append(A, Rest, Ws), A \== [],
    append(I, B, Rest), !.
classify(Ws, unmarked, Ws).

analyse(Text) :-
    format("~nPassage: ~w~n", [Text]),
    sentences(Text, Ss),
    foldl(label, Ss, 1-[], _-Labels0), reverse(Labels0, Labels),
    forall(member(N-Role-Ws, Labels),
           ( atomic_list_concat(Ws, ' ', S), format("  (~w) [~w] ~w~n", [N, Role, S]) )),
    findall(N, member(N-premise-_, Labels), Ps),
    findall(N, member(N-conclusion-_, Labels), Cs),
    (   Cs == [] -> writeln('  No conclusion indicator: possibly not an argument (an explanation or report).')
    ;   Ps == [] -> format("  Diagram: unmarked statements support conclusion ~w~n", [Cs])
    ;   atomic_list_concat(Ps, ' + ', PA),
        format("  Diagram: (~w) --> ~w~n", [PA, Cs])
    ).

% split "since X and since Y" into [X, Y]
split_premises(Ws, Ps) :-
    ( premise_indicator(I), append(I, W1, Ws) -> true ; W1 = Ws ),
    (   append(A, [and|Rest], W1), premise_indicator(I2), append(I2, _, Rest)
    ->  split_premises(Rest, Ps1), Ps = [A|Ps1]
    ;   Ps = [W1]
    ).

label(Ws, N0-Acc, N-Acc1) :-
    classify(Ws, Role, Rest),
    (   Role = mixed2(Ps, C)
    ->  foldl([P, K0-A0, K-[K0-premise-P|A0]]>>(K is K0 + 1), Ps, N0-Acc, K1-Acc0),
        Acc1 = [K1-conclusion-C|Acc0], N is K1 + 1
    ;   Role = mixed(A, B)
    ->  N1 is N0 + 1, N is N0 + 2,
        Acc1 = [N1-premise-B, N0-conclusion-A|Acc]
    ;   Role == unmarked
    ->  N is N0 + 1, Acc1 = [N0-premise-Rest|Acc]     % default: treat as support
    ;   N is N0 + 1, Acc1 = [N0-Role-Rest|Acc]
    ).

main :-
    analyse("All metals conduct electricity. Copper is a metal. Therefore copper conducts electricity."),
    analyse("The roads are wet because it rained last night."),
    analyse("Since the patient has a high fever and since the blood test is positive, we can conclude that the patient has typhoid."),
    analyse("The match was cancelled; the stadium was flooded; the fans went home.").
