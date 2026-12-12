% Course: CSC483 Decision Support System and Expert System
% Unit 4: Expert Systems - architecture: knowledge base, inference engine,
% working memory, explanation facility, user interface.
% A small MYCIN-style shell: rules carry certainty factors (CF, -1..1),
% the engine backward-chains over them, asks the user for evidence with
% a CF, answers WHY (during questioning) and HOW (after a conclusion).
% Run (scripted demo): swipl -q -g main -t halt dss_expert_system_shell.pl
% Run (interactive):   swipl -q -g run -t halt dss_expert_system_shell.pl
%   answer each question with a number from -1 (surely no) to 1 (surely yes),
%   or why.   e.g.  0.8.

:- dynamic known/2.          % known(Fact, CF) - working memory
:- dynamic script/1.

% ---- Knowledge base: rule(Id, Conclusion, Premises, CF) -----------------
% Domain: which investment suits a client
rule(r1, invest(stocks),      [risk_tolerance(high), horizon(long)],        0.8).
rule(r2, invest(stocks),      [young_investor, steady_income],              0.4).
rule(r3, invest(bonds),       [risk_tolerance(low), needs_regular_income],  0.8).
rule(r4, invest(bonds),       [horizon(medium)],                            0.3).
rule(r5, invest(fixed_deposit), [risk_tolerance(low), horizon(short)],      0.9).
rule(r6, risk_tolerance(high), [young_investor, no_dependents],             0.7).
rule(r7, risk_tolerance(high), [experienced_investor],                      0.6).
rule(r8, risk_tolerance(low),  [retired],                                   0.8).
rule(r9, horizon(long),        [young_investor],                            0.6).

goal(invest(_)).

% Facts that can be asked of the user
askable(young_investor,       'Is the client under 35 years old?').
askable(no_dependents,        'Does the client have no dependents?').
askable(experienced_investor, 'Has the client invested in shares before?').
askable(steady_income,        'Does the client have a steady income?').
askable(retired,              'Is the client retired?').
askable(needs_regular_income, 'Does the client need regular income from the investment?').
askable(horizon(medium),      'Is the investment horizon 3-7 years?').
askable(horizon(short),       'Is the investment horizon under 3 years?').

% ---- Certainty factor algebra --------------------------------------------
% Combine two CFs for the same conclusion (MYCIN parallel combination)
combine(A, B, C) :- A >= 0, B >= 0, !, C is A + B - A * B.
combine(A, B, C) :- A < 0, B < 0, !, C is A + B + A * B.
combine(A, B, C) :- C is (A + B) / (1 - min(abs(A), abs(B))).

% ---- Inference engine (backward chaining) --------------------------------
% cf(Fact, Stack, CF): Stack holds the rules being tried (for WHY)
cf(F, _, CF) :- known(F, CF), !.
cf(F, Stack, CF) :-
    askable(F, _), \+ rule(_, F, _, _), !,
    ask(F, Stack, CF), assertz(known(F, CF)).
cf(F, Stack, CF) :-
    findall(C, ( rule(Id, F, Ps, RCF),
                 premises_cf(Ps, [Id|Stack], PCF),
                 PCF > 0.2,                         % threshold: rule fires
                 C is RCF * PCF ), Cs),
    foldl([X, A0, A]>>combine(X, A0, A), Cs, 0, CF0),
    ( askable(F, _) -> ask(F, Stack, AF), combine(CF0, AF, CF) ; CF = CF0 ),
    assertz(known(F, CF)).

% Conjunction of premises: minimum CF; stop early once one is weak
premises_cf([], _, 1).
premises_cf([P|Ps], S, CF) :-
    cf(P, S, C1),
    (   C1 =< 0.2 -> CF = C1
    ;   premises_cf(Ps, S, C2), CF is min(C1, C2)
    ).

ask(F, Stack, CF) :-
    askable(F, Q), format("  ~w ", [Q]),
    read_answer(A),
    (   A == why
    ->  explain_why(Stack), ask(F, Stack, CF)
    ;   number(A), A >= -1, A =< 1 -> CF = A
    ;   writeln('  please answer a number between -1 and 1, or why.'), ask(F, Stack, CF)
    ).

read_answer(A) :-
    (   retract(script([A|Rest])) -> assertz(script(Rest)), writeln(A)
    ;   read(A)
    ).

% ---- Explanation facility ------------------------------------------------
explain_why([]) :- writeln('  WHY: this is a top-level question.').
explain_why([Id|_]) :-
    rule(Id, C, Ps, CF),
    format("  WHY: I am trying rule ~w:~n       IF ~w THEN ~w (CF ~w)~n", [Id, Ps, C, CF]).

how(F) :- how(F, 1).
how(F, D) :-
    known(F, CF), tab(D * 2),
    (   askable(F, _), \+ rule(_, F, _, _)
    ->  format("~w (CF ~2f) - told by the user~n", [F, CF])
    ;   format("~w (CF ~2f) concluded from:~n", [F, CF]),
        forall(( rule(Id, F, Ps, _), forall(member(P, Ps), (known(P, C), C > 0.2)) ),
               ( tab(D * 2 + 2), format("rule ~w~n", [Id]),
                 forall(member(P, Ps), how(P, D + 2)) ))
    ).

% ---- Consultation --------------------------------------------------------
consult :-
    retractall(known(_, _)),
    findall(G, goal(G), [G0]),
    findall(G0-CF, ( rule(_, G0, _, _), \+ known(G0, _), cf(G0, [], CF) ), _),
    findall(CF-G, ( goal(G), known(G, CF) ), Rs0),
    sort(0, @>=, Rs0, Rs),
    writeln('Conclusions (best first):'),
    forall(member(CF-G, Rs), format("  ~w~t~32|CF = ~2f~n", [G, CF])),
    (   Rs = [Best-BG|_], Best > 0.2
    ->  format("Recommendation: ~w~nHOW was this concluded?~n", [BG]), how(BG)
    ;   writeln('No recommendation can be made with confidence.')
    ).

demo(Title, Answers) :-
    format("~n=== ~w ===~n", [Title]),
    retractall(script(_)), assertz(script(Answers)),
    consult,
    retractall(script(_)).

main :-
    demo('Client 1: young professional',
         [0.9, 0.8, why, 0.3, 1.0, -1, -0.5]),
    demo('Client 2: retired person',
         [-1, 0.2, 1.0, 0.9, -0.3, 0.7]).

run :- writeln('Answer with a number from -1 to 1 followed by a full stop, or why.'), consult.
